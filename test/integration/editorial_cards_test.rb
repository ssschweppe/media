require "test_helper"

class EditorialCardsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @editor = User.create!(nickname: "Редактор", role: "admin", email: "editor@sample.test", password: SecureRandom.hex(16))
    @rubric = Rubric.create!(name: "Госзаказ под лупой", slug: "goszakaz-pod-lupoj")
    @fields = { title: "Музей", slug: "guide", kind: "article", status: "published",
                rubric_id: @rubric.id, body: "## Как проверить контракт", card_ready: "1", stages: ["idea"] }
    sign_in @editor
  end

  test "публикация открывается по карточке, архив исчезает из поиска и с прямого адреса" do
    get new_admin_post_path
    assert_select "#post_card_ready[checked]"
    assert_select "#post_kind option[value=question]", 0
    assert_select "button[name=preview][formtarget=_blank]"
    post admin_posts_path, params: { post: @fields }
    article = Post.find_by!(slug: "guide")
    url = material_path(@rubric.slug, article.slug)
    assert article.openable?
    get materials_path(q: "Музей")
    assert_select "a.tk-card[href=?] svg.tk-ill", url
    assert_select ".tk-cover img", 0
    get rubric_path(@rubric.slug)
    assert_select "a.tk-row[href=?]", url
    get root_path
    assert_select "#project a.pick-card[href=?]", url
    get url
    assert_select ".article-body h2", text: "Как проверить контракт"
    post bookmarks_path(post_id: article.id)
    get account_bookmarks_path
    assert_select "a.tk-card[href=?]", url
    patch admin_post_path(article), params: { post: { status: "archived" } }
    get materials_path(q: "Музей")
    assert_select "a.tk-card[href=?]", url, 0
    get url
    assert_response :not_found
  end

  test "предпросмотр не публикует и не меняет черновик и его стадии" do
    assert_no_difference "Post.count" do
      post admin_posts_path, params: { post: @fields, preview: "1" }
      assert_response :success
      assert_select ".article-body h2"
      assert_select ".discussion", 0
    end
    draft = Post.create!(@fields.merge(status: "draft"))
    patch admin_post_path(draft), params: { post: @fields.merge(title: "Правка", stages: ["support"]), preview: "1" }
    assert_select ".tk-story h1", text: "Правка"
    assert_equal "Музей", draft.reload.title
    assert_equal "draft", draft.status
    assert_equal ["idea"], draft.stages
  end

  test "заглушка отключена, прежний разбор остаётся интерактивным и имеет SVG" do
    mock = Post.create!(@fields.merge(card_ready: false))
    museum = Post.create!(@fields.merge(card_ready: false, slug: "museum-contract"))
    museum.update_column(:cover, "old.jpg")
    assert_not mock.openable?
    assert museum.openable?
    get materials_path
    assert_select "article.tk-card[aria-disabled=true]", 1
    assert_select "a.tk-card[href=?] svg.tk-ill", material_path(@rubric.slug, museum.slug)
    assert_select ".tk-cover img", 0
    get material_path(@rubric.slug, museum.slug)
    assert_select "#material-museum-contract .mat-cover svg"
    get edit_admin_post_path(museum)
    assert_select "#post_slug[readonly]"
    assert_select "#post_card_ready", 0
    patch admin_post_path(museum), params: { post: @fields, preview: "1" }
    assert_select "#material-museum-contract"
  end
end
