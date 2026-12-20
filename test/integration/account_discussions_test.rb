require "test_helper"

class AccountDiscussionsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @password = SecureRandom.hex(12)
    @reader = User.create!(email: "reader@sample.test", nickname: "Анна", password: @password)
    @other = User.create!(email: "other@sample.test", nickname: "Ирина", password: @password)
    @rubric = Rubric.create!(name: "Тесты", slug: "testy")
    @category = Category.create!(name: "Сайт", slug: "website")
    @post = article("project")
  end

  test "основной проект обязателен и бюджет проверяется до сохранения" do
    sign_in @reader
    fields = { title: "Сайт", category_id: @category.id, stage: "idea" }
    assert_no_difference "Project.count" do
      post account_projects_path, params: { project: fields.merge(budget_min: 50) }
      assert_response :unprocessable_content
      post account_projects_path, params: { project: fields.except(:category_id).merge(budget_unknown: "1") }
      assert_response :unprocessable_content
    end
    post account_projects_path, params: { project: fields.merge(budget_unknown: "1", is_primary: "0") }
    assert @reader.reload.primary_project
    first = @reader.primary_project
    post account_projects_path, params: { project: fields.merge(title: "Сайт 2", budget_unknown: "1", is_primary: "1") }
    assert_not first.reload.is_primary?
    delete account_project_path(@reader.reload.primary_project)
    assert first.reload.is_primary?
    sign_in @other
    delete account_project_path(first)
    assert_response :not_found
  end

  test "комментарий редактирует автор первые 15 минут, после удаления остаются ответы" do
    comment = @post.comments.create!(user: @reader, body: "Текст")
    path = post_comment_path(@post.slug, comment)
    sign_in @other
    patch path, params: { comment: { body: "Чужое" } }
    assert_response :not_found
    reply = @post.comments.create!(user: @other, body: "Ответ", parent: comment)
    sign_in @reader
    patch path, params: { comment: { body: "Правка" } }
    assert_equal "Правка", comment.reload.body
    travel 16.minutes do
      patch path, params: { comment: { body: "Поздняя правка" } }
      assert_response :forbidden
      assert_equal "Правка", comment.reload.body
      delete path
      assert_equal "deleted", comment.reload.status
      assert_equal comment, reply.reload.parent
    end
  end

  test "первые десять веток и возврат после реакции в дальней ветке" do
    sign_in @reader
    first = @post.comments.create!(body: "Начало")
    10.times { |i| @post.comments.create!(body: i.to_s) }
    get material_path(@rubric.slug, @post.slug)
    assert_select ".discussion-list > .comment", 10
    get material_path(@rubric.slug, @post.slug, shown: 20)
    assert_select ".discussion-list > .comment", 11
    2.times { |i| @post.comments.create!(body: "Ответ #{i}", parent: first) }
    reply = first.replies.last
    post post_useful_path(@post.slug, comment_id: reply.id)
    assert_equal 1, reply.reload.reactions_count
    follow_redirect!
    assert_select "#comment-#{reply.id}"
    post post_useful_path(@post.slug, comment_id: reply.id)
    assert_equal 0, reply.reload.reactions_count
  end

  test "гость отмечает полезный материал и возвращается к нему после входа" do
    post post_useful_path(@post.slug)
    assert_redirected_to new_user_session_path
    post user_session_path, params: { user: { email: @reader.email, password: @password } }
    assert_redirected_to material_path(@rubric.slug, @post.slug, anchor: "feedback")
    assert_equal 1, @post.reload.reactions_count
    assert_equal @reader, @post.reactions.first.user
  end

  test "подбор включает категории и теги подписок, выводит непрочитанные и совпавшие стадии раньше" do
    project = @reader.projects.create!(category: @category, title: "Проект", stage: "idea")
    another = Category.create!(name: "Чат", slug: "chat")
    followed = Category.create!(name: "Магазин", slug: "shop")
    subscribed = article("subscription", category: followed)
    tagged = article("tagged", category: another, tag_list: "цена")
    hidden = article("hidden", category: another)
    same = article("construction", stages: [ "idea" ])
    article("newer", stages: [ "idea" ])
    @reader.follows.create!(followable: followed)
    @reader.follows.create!(followable: tagged.tags.first)
    @reader.viewings.create!(post: @post)
    match = project.attributes.slice("category_id", "stage")
    list = MaterialsFilter.new({ mine: "1" }, project: project, match: match).posts(nil, nil).to_a
    assert_equal same, list.first
    assert_equal @post, list.last
    assert_includes list, subscribed
    assert_includes list, tagged
    assert_not_includes list, hidden
  end

  test "подборка вошедшего без проекта не становится проектом при повторном входе" do
    sign_in @reader
    patch match_profile_path, params: { category_id: @category.id, stage: "idea" }
    delete destroy_user_session_path
    assert_no_difference "Project.count" do
      post user_session_path, params: { user: { email: @reader.email, password: @password } }
    end
    get materials_path(mine: 1)
    assert_select ".tk-project-pill.on"
  end

  test "вход после гостевого подбора не создаёт проект" do
    patch match_profile_path, params: { category_id: @category.id, stage: "choosing" }
    get new_user_registration_path
    assert_select ".auth-panel input[type=checkbox]", 1
    assert_select "#user_consent"
    assert_no_difference "Project.count" do
      post user_session_path, params: { user: { email: @reader.email, password: @password } }
    end
    get materials_path(mine: 1)
    assert_select ".tk-project-pill.on"
    assert_select "input[name=stage][checked][value=choosing]"
  end

  test "вход из обсуждения возвращает к комментариям" do
    get post_join_discussion_path(@post.slug)
    assert_redirected_to new_user_session_path
    follow_redirect!
    post user_session_path, params: { user: { email: @reader.email, password: @password } }
    assert_redirected_to material_path(@rubric.slug, @post.slug, anchor: "comments")
  end

  test "чтение одного ответа сохраняет остальные уведомления" do
    sign_in @reader
    older, newer = %w[first second].map do |slug|
      question = article(slug, author: @reader, kind: "question")
      answer = question.answers.create!(body: slug, status: "visible")
      question.create_question_detail!(best_answer: answer)
      question
    end
    get account_question_path(newer), headers: { "X-Sec-Purpose" => "prefetch" }
    assert_equal newer, @reader.new_answer
    get account_question_path(newer)
    assert_equal older, @reader.new_answer
    get account_question_path(older)
    assert_nil @reader.new_answer
    newer.answers.first.update!(body: "Дополнение")
    assert_equal newer, @reader.new_answer
    get account_question_path(newer)
    assert_nil @reader.new_answer
  end

  test "подбор сохраняет ответы и явное выключение независимо от фильтров" do
    patch match_profile_path, params: { category_id: @category.id, stage: "idea" }
    get materials_path
    assert_select ".tk-project-pill.on"
    get materials_path(mine: 0)
    get materials_path
    assert_select ".tk-project-pill.on"
    get css_select(".tk-toggle").first["href"]
    get materials_path(q: "project")
    assert_select ".tk-project-pill.on", 0
    assert_select ".tk-toggle[aria-checked=false]"
    get css_select(".tk-toggle").first["href"]
    get materials_path
    assert_select ".tk-project-pill.on"
  end

  test "на главной и в кабинете только готовые карточки без повторов" do
    article("construction", stages: %w[choosing in_progress])
    article("shop-inside", stages: %w[choosing in_progress])
    article("slova-app", stages: %w[idea choosing])
    get root_path(stage: "idea")
    assert_select "#project a.pick-card", 2
    assert_select "#latest a.tk-card", 1
    assert_select "#latest [aria-disabled=true]", 0
    get root_path(stage: "choosing"), headers: { "Turbo-Frame" => "project" }
    assert_select 'turbo-stream[target="latest"]'
    get root_path(stage: "launched")
    assert_select "#project a.pick-card", 2
    sign_in @reader
    assert_no_difference "Viewing.count" do
      get material_path(@rubric.slug, @post.slug), headers: { "X-Sec-Purpose" => "prefetch" }
    end
    assert_difference "Viewing.count" do
      get material_path(@rubric.slug, @post.slug)
    end
    @reader.projects.create!(category: @category, title: "Сайт", stage: "idea", budget_min: 100000, budget_max: 1200000)
    get account_path
    assert_match "100 000–1 200 000", response.body
    assert_select ".account-grid [aria-disabled=true]", 0
    get root_path
    assert_select "#project [aria-disabled=true], #latest [aria-disabled=true]", 0
    links = css_select("#project .pick-card, #project .pick-row, #latest .tk-card").map { |node| node["href"] }
    assert_equal 3, links.uniq.size
    assert_equal links.uniq, links
  end

  test "при отсутствии открытых материалов под проект остаётся выход к другим разборам" do
    sign_in @reader
    other = Category.create!(name: "Приложение", slug: "app")
    article("construction", category: other)
    @reader.projects.create!(category: @category, title: "Магазин", stage: "done")
    get root_path
    assert_select "#project .pick-card", 0
    assert_select '#project a[href="#latest"]'
    assert_select "#latest a.tk-card", 1
    assert_no_match "Пересчитать", response.body
    get account_path
    assert_select ".account-grid .tk-card", 0
    get preview_account_projects_path(category_id: @category.id, stage: "done")
    assert_select ".project-preview a", text: "Другие материалы"
    get materials_path
    assert_select ".tk-project-pill.on"
    assert_select "a", text: "Посмотреть доступные разборы"
    get materials_path(mine: 0)
    get materials_path
    assert_select ".tk-project-pill.on"
  end

  test "история оставляет непрочитанные примеры и не повторяет их в новом" do
    sign_in @reader
    seen = article("construction", category: @category)
    article("slova-app", category: @category)
    @reader.viewings.create!(post: seen)
    get root_path
    assert_select '#project .pick-card[href*="slova-app"]'
    assert_select '#project .pick-card[href*="construction"]', 0
    assert_select '#latest .tk-card[href*="slova-app"]', 0
  end

  private


  def article(slug, **options)
    Post.create!(title: slug, slug: slug, body: "Описание", rubric: @rubric, status: "published", **options)
  end
end
