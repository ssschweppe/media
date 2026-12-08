require "test_helper"

class ModelsTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(email: "a@example.com", nickname: "Аня", password: SecureRandom.hex(8))
    @rubric = Rubric.create!(name: "Кейсы", slug: "cases")
    @post = Post.create!(rubric: @rubric, title: "Пост", slug: "post", body: "Текст", status: "published")
  end

  test "ник занят и в другом регистре" do
    twin = User.new(email: "b@example.com", nickname: "АНЯ", password: SecureRandom.hex(8))
    assert_not twin.valid?
    assert twin.errors.of_kind?(:nickname, :taken)
  end

  test "на ответ ответить нельзя: вложенность в один уровень" do
    top = @post.comments.create!(user: @user, body: "1")
    reply = @post.comments.create!(user: @user, parent: top, body: "2")

    assert_not @post.comments.new(user: @user, parent: reply, body: "3").valid?
    assert_equal 2, @post.reload.comments_count
  end

  test "основной проект один" do
    first = @user.projects.create!(title: "Первый")
    second = @user.projects.create!(title: "Второй", is_primary: true)

    assert_not first.reload.is_primary
    assert_equal second, @user.reload.primary_project
  end

  test "подписка и «Полезно» полиморфны" do
    category = Category.create!(name: "Магазин", slug: "shop")
    @post.update!(tag_list: "сметы")

    assert @user.follows.create!(followable: category).persisted?
    assert @user.follows.create!(followable: @post.tags.first).persisted?
    @user.reactions.create!(reactable: @post)
    assert_equal 1, @post.reload.reactions_count
  end

  test "пост и пользователь удаляются вместе со связями" do
    question = Post.create!(kind: "question", title: "Вопрос", body: "?", status: "published")
    answer = question.answers.create!(user: @user, body: "!")
    question.create_question_detail!(best_answer: answer)
    @user.collections.create!(title: "Мои").collection_items.create!(item: answer)
    @post.comments.create!(user: @user, body: "1")
    PostLink.create!(post: question, linked_post: @post)

    assert question.destroy
    assert @user.destroy
    assert_nil @post.comments.first.reload.user
    assert @post.destroy
  end
end
