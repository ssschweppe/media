require "test_helper"

class EditorialReviewTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @editor = User.create!(email: "editor@example.test", password: SecureRandom.hex(10), nickname: "Редактор", role: "admin")
    @reader = User.create!(email: "reader@example.test", password: SecureRandom.hex(10), nickname: "Читатель")
    @question = @reader.posts.create!(kind: "question", title: "Частный вопрос", body: "Контекст для редакции", status: "pending")
    @question.create_question_detail!
    sign_in @editor
  end

  test "очередь и решение доступны только редактору" do
    sign_in @reader
    get admin_questions_path
    assert_redirected_to root_path
    patch admin_question_path(@question), params: { decision: "reject", reason: "Текст" }
    assert_equal "pending", @question.reload.status
  end

  test "отказ требует причины и позволяет повторную отправку" do
    get admin_root_path
    assert_response :ok
    get admin_questions_path
    assert_select "h2 a", text: @question.title
    patch admin_question_path(@question), params: { decision: "reject", reason: " " }
    assert_response :unprocessable_entity
    assert_equal "pending", @question.reload.status
    patch admin_question_path(@question), params: { decision: "reject", reason: "Уточните бюджет" }
    assert_equal "rejected", @question.reload.status
    get admin_questions_path(filter: "rejected")
    assert_select "h2 a", text: @question.title
    sign_in @reader
    get account_questions_path
    assert_includes response.body, "Уточните бюджет"
    patch account_question_path(@question), params: { post: { title: "Уточнение", body: "Десять тысяч" } }
    assert_equal "pending", @question.reload.status
    assert_nil @question.reject_reason
  end

  test "публичная версия, исправление, снятие и повторная публикация ответа" do
    path = admin_question_path(@question)
    data = { decision: "publish", public_title: "Как сравнить цены?", answer: "Сверьте объём работ." }
    patch path, params: data.merge(answer: " ")
    assert_response :unprocessable_entity
    assert_nil @question.reload.question_detail.best_answer
    assert_difference "Answer.count", 1 do
      patch path, params: data
      assert_redirected_to path
    end
    assert_equal @question, @reader.new_answer
    get admin_questions_path(filter: "answered")
    assert_select "h2 a", text: @question.title
    get root_path
    assert_includes response.body, data[:public_title]
    assert_not_includes response.body, @question.title
    get "/api/v1/questions/#{@question.slug}"
    assert_not_includes response.body, @question.body
    assert_not_includes response.body, @reader.nickname
    assert_no_difference "Answer.count" do
      patch path, params: data.merge(answer: "Новое пояснение")
    end
    assert_equal "Новое пояснение", @question.reload.question_detail.best_answer.body
    patch path, params: { decision: "withdraw" }
    assert_nil @reader.new_answer
    get root_path
    assert_not_includes response.body, data[:public_title]
    patch path, params: data
    assert_equal 4, EditorialChange.where(post: @question).count
    assert_equal 1, @question.answers.visible.count
  end

  test "список постов сохраняет фильтры, комментарий можно скрыть и вернуть" do
    rubric = Rubric.create!(name: "Кейсы", slug: "cases")
    post = Post.create!(title: "Сайт офиса", slug: "biz-site", status: "published", rubric: rubric, body: "Смета")
    get admin_posts_path(q: "BIZ-", status: "published", rubric_id: rubric.id, kind: post.kind)
    assert_response :ok
    assert_select "tbody tr", 1
    get "/api/v1/posts/#{post.slug}"
    assert_match(/\.svg\z/, response.parsed_body["cover_url"])
    patch admin_post_path(post), params: { post: { title: "Обновлённый сайт офиса" } }
    assert_equal @editor, EditorialChange.find_by!(post: post).user
    get admin_post_path(post)
    assert_select "a[href*='q=BIZ-']"
    comment = post.comments.create!(user: @reader, body: "Сколько стоит поддержка?")
    get admin_comments_path(q: "ОФИСА")
    assert_select "article", 1
    patch admin_comment_path(comment), params: { from: "queue", q: "ОФИСА" }
    assert comment.reload.hidden?
    follow_redirect!
    assert_select "article", 1
    patch admin_comment_path(comment)
    assert_not comment.reload.hidden?
    assert_includes response.location, "#comment-#{comment.id}"
  end
end
