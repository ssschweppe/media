require "test_helper"

class SiteTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @rubric = Rubric.create!(name: "Кейсы", slug: "cases")
    @post = Post.create!(rubric: @rubric, title: "Пост", slug: "post", body: "Текст",
                         status: "published", tag_list: "сметы")
    @password = SecureRandom.hex(8)
    @reader = User.create!(email: "a@example.com", nickname: "Аня", password: @password)
    @admin = User.create!(email: "b@example.com", nickname: "Редакция", password: @password, role: "admin")
  end

  test "список по тегу и страница поста открываются" do
    get posts_path(tag: "сметы")
    assert_response :moved_permanently
    follow_redirect!
    assert_select ".tk-card", 1

    get posts_path(tag: "нет такого")
    assert_response :moved_permanently
    follow_redirect!
    assert_select ".tk-card", 0

    get post_path("post")
    assert_redirected_to material_path("cases", "post")
    follow_redirect!
    assert_select ".tags a", "сметы"
  end

  test "комментировать может только вошедший, ответ виден под комментарием" do
    post post_comments_path("post"), params: { comment: { body: "Гость" } }
    assert_redirected_to new_user_session_path

    sign_in @reader
    post post_comments_path("post"), params: { comment: { body: "Первый" } }
    post post_comments_path("post"), params: { comment: { body: "Ответ", parent_id: Comment.last.id } }

    get post_path("post")
    assert_redirected_to material_path("cases", "post")
    follow_redirect!
    assert_select ".comment-replies .comment p", "Ответ"
  end

  test "скрывает комментарии только администратор" do
    comment = @post.comments.create!(user: @reader, body: "Спам")

    sign_in @reader
    patch admin_comment_path(comment)
    assert_not comment.reload.hidden?

    sign_in @admin
    patch admin_comment_path(comment)
    assert comment.reload.hidden?
  end

  test "регистрация с ником" do
    post user_registration_path, params: { user: { consent: "1", nickname: "Боря", email: "c@example.com",
                                                   password: @password, password_confirmation: @password } }
    assert_equal "Боря", User.find_by(email: "c@example.com")&.nickname
  end

  test "админка поста сохраняет теги и стадии" do
    sign_in @admin
    patch admin_post_path(@post), params: { post: { tag_list: "сметы, поддержка", stages: [ "", "idea" ] } }

    assert_equal %w[поддержка сметы], @post.reload.tag_list.sort
    assert_equal [ "idea" ], @post.stages

    get edit_admin_post_path(@post)
    assert_response :success
    get admin_post_path(@post)
    assert_response :success
  end
end
