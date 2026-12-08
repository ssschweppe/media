class CommentsController < ApplicationController
  before_action :authenticate_user!

  def create
    post = Post.published.materials.find_by!(slug: params.expect(:post_slug))
    comment = post.comments.new(params.expect(comment: [ :body, :parent_id ]))
    comment.user = current_user

    if comment.save
      redirect_to post_path(post.slug, anchor: "comment-#{comment.id}")
    else
      redirect_to post_path(post.slug, anchor: "comments"), alert: comment.errors.full_messages.to_sentence
    end
  end
end
