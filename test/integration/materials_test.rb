require "test_helper"

class MaterialsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @category = Category.create!(slug: "shop", name: "Магазин")
    @rubric = Rubric.create!(slug: "testy", name: "Тесты")
    @post = Post.create!(rubric: @rubric, title: "Цена сайта", slug: "cena", status: "published",
                         body: "Пример", stages: [ "idea" ], tag_list: "цена")
  end

  test "публичные страницы и рубрики" do
    get root_path
    assert_response :success
    UiHelper::SECTIONS.each_key do |slug|
      get rubric_path(slug)
      assert_response :success
      assert_select "#feature", 1
    end
    get rubric_path("unknown")
    assert_response :not_found
    get material_path("wrong", @post.slug)
    assert_redirected_to material_path(@rubric.slug, @post.slug)
  end

  test "поиск, тег, тип и стадия вместе находят общий материал" do
    get materials_path(q: "ЦЕНА", tag: "цена", type: @category.slug, stage: "idea")
    assert_select ".tk-card", 1
    get materials_path(stage: "support")
    assert_select ".tk-card", 0
  end

  test "мобильная панель считает материалы с поиском, проектом и фильтрами текущей рубрики" do
    patch match_profile_path, params: { category_id: @category.id, stage: "idea" }
    filters = { mine: "1", q: "Цена", type: @category.slug, tag: "цена", stage: "idea" }
    get rubric_path(@rubric.slug, filters), as: :json
    assert_response :success
    assert_equal "1 материал", response.parsed_body["label"]
    get rubric_path(@rubric.slug, filters.merge(stage: "done")), as: :json
    assert_equal "0 материалов", response.parsed_body["label"]
    get rubric_path(@rubric.slug, filters)
    assert_select "dialog#filter-sheet", 1
    assert_select "#filter-sheet input[name=mine][value=\"1\"]", 1
    assert_select "#filter-sheet input[type=checkbox][checked]", 3
  end

  test "ответы гостя остаются подборкой до явного создания проекта, закладка переходит в профиль" do
    patch match_profile_path, params: { category_id: @category.id, stage: "idea" }
    assert_redirected_to materials_path(mine: 1)
    follow_redirect!
    assert_match "подобрано под:", response.body
    post bookmarks_path(post_id: @post.id)
    assert_redirected_to new_user_session_path
    post user_registration_path, params: { user: { consent: "1", nickname: "Тома", email: "reader@sample.test", password: SecureRandom.hex(12) } }
    user = User.find_by!(email: "reader@sample.test")
    assert_empty user.projects
    get materials_path(mine: 1)
    assert_select ".tk-project-pill.on"
    get new_account_project_path
    assert_select "input[name=?][checked][value=?]", "project[category_id]", @category.id.to_s
    post account_projects_path, params: { project: { title: "Первый проект", category_id: @category.id, stage: "idea", budget_unknown: "1" } }
    assert_equal @category, user.reload.primary_project.category
    assert_equal "idea", user.primary_project.stage
    assert_equal @post, user.collections.first.collection_items.first.item
    get material_path(@rubric.slug, @post.slug)
    assert_response :success
    assert_equal [ @post.id ], user.viewings.pluck(:post_id)
  end

  test "чужая закладка защищена" do
    owner = User.create!(nickname: "Егор", email: "owner@sample.test", password: SecureRandom.hex(12))
    bookmark = owner.collections.create!(title: "Сохранённое").collection_items.create!(item: @post)
    guest = User.create!(nickname: "Нина", email: "guest@sample.test", password: SecureRandom.hex(12))
    guest.collections.create!(title: "Сохранённое")
    sign_in guest
    delete bookmark_path(bookmark)
    assert_response :not_found
    assert CollectionItem.exists?(bookmark.id)
  end
  test "примеры материалов по макетам v2b открываются своим шаблоном" do
    rubrics = { "strike" => "chto-by-my-vykinuli", "hours" => "skolko-stoilo-by", "lens" => "goszakaz-pod-lupoj",
                "layers" => "vnutri-produkta", "quiz" => "testy" }
    ExamplesHelper::EXAMPLES.each do |slug, example|
      rubric = Rubric.find_or_create_by!(slug: rubrics.fetch(example[:partial])) { |r| r.name = example[:partial] }
      Post.create!(rubric: rubric, title: slug, slug: slug, status: "published", body: "Пример")
    end
    ExamplesHelper::EXAMPLES.each do |slug, example|
      get material_path(rubrics.fetch(example[:partial]), slug)
      assert_response :success
      assert_select "h1", example[:title]
      example[:anchors].each { |id, _| assert_select "##{id}", 1 }
      assert_select ".mat-more .tk-card", minimum: 1
    end
  end
end
