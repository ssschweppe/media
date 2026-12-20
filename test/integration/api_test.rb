require "test_helper"

class ApiTest < ActionDispatch::IntegrationTest
  setup do
    @shop = Category.create!(name: "Интернет-магазин", slug: "shop", position: 1)
    app = Category.create!(name: "Приложение", slug: "app", position: 2)
    ChecklistBlock.create!(code: "backups", title: "Копии", position: 1)
    ChecklistBlock.create!(code: "payment", title: "Оплата", position: 2, category: @shop)
    ChecklistBlock.create!(code: "stores", title: "Магазины приложений", position: 3, category: app)
    ChecklistBlock.create!(code: "old", title: "Отключён", position: 4, active: false)
  end

  test "список типов продуктов" do
    get "/api/v1/categories"

    assert_response :success
    assert_equal %w[shop app], response.parsed_body["categories"].pluck("slug")
  end

  test "в чек-листе общие пункты и пункты выбранного типа" do
    get "/api/v1/checklists/shop"

    assert_equal "Интернет-магазин", response.parsed_body["category"]
    assert_equal %w[backups payment], response.parsed_body["blocks"].pluck("code")
  end

  test "неизвестный тип не найден" do
    get "/api/v1/checklists/nothing"
    assert_response :not_found
  end

  test "на сайте раздел инструментов пока заглушка, чек-листы только в API" do
    get "/checklists"
    assert_select "h1", "Инструменты"
    assert_select ".tk-tool button[disabled]", 2

    get "/checklists/shop"
    assert_redirected_to "/checklists"

    get "/comparison"
    assert_redirected_to "/checklists"
  end

  test "CORS разрешён мини-приложению и не разрешён чужим" do
    get "/api/v1/categories", headers: { "Origin" => "http://localhost:5173" }
    assert_equal "http://localhost:5173", response.headers["access-control-allow-origin"]

    get "/api/v1/categories", headers: { "Origin" => "http://evil.example" }
    assert_nil response.headers["access-control-allow-origin"]
  end

  test "лента, материал, вопросы, цены и о проекте отдаются на чтение" do
    rubric = Rubric.create!(name: "Разбор", slug: "razbor")
    Post.create!(title: "Статья", slug: "a", body: "**текст** <script>x</script>", status: "published", rubric: rubric, category: @shop)
    Post.create!(title: "Черновик", slug: "draft", rubric: rubric)
    question = Post.create!(title: "Вопрос", kind: "question", body: "?", status: "published")

    get "/api/v1/posts", params: { category: "shop", stage: "idea" }
    assert_equal %w[a], response.parsed_body["posts"].pluck("slug")

    get "/api/v1/posts/a"
    assert_includes response.parsed_body["body_html"], "<strong>текст</strong>"
    assert_not_includes response.parsed_body["body_html"], "<script>"

    get "/api/v1/posts/draft"
    assert_response :not_found

    get "/api/v1/questions"
    assert_equal [ question.slug ], response.parsed_body["questions"].pluck("slug")

    get "/api/v1/questions/#{question.slug}"
    assert_equal [], response.parsed_body["answers"]

    get "/api/v1/prices"
    assert_equal false, response.parsed_body["prices"].first["enough"]

    get "/api/v1/about"
    assert_equal %w[razbor], response.parsed_body["rubrics"].pluck("slug")
  end

  test "записи через API нет" do
    post "/api/v1/categories"
    assert_response :not_found
  end
end
