# Модерация: администратор скрывает комментарий и может вернуть его
class Admin::CommentsController < Admin::BaseController
  def update
    comment = Comment.find(params.expect(:id))
    comment.update!(status: comment.hidden? ? "visible" : "hidden")
    redirect_to post_path(comment.post.slug, anchor: "comments"), status: :see_other
  end
end
