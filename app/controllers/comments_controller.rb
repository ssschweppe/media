class CommentsController < ApplicationController
  before_action :authenticate_user!, except: :join
  before_action :load_post

  def join
    return redirect_to destination if current_user

    store_location_for(:user, destination)
    redirect_to new_user_session_path
  end

  def create
    comment = @post.comments.new(params.expect(comment: [ :body, :parent_id ]))
    comment.user = current_user
    if comment.save
      redirect_to_discussion destination(comment)
    else
      head :unprocessable_content
    end
  end

  def update
    comment = own_comment
    return head :forbidden unless comment.editable_by?(current_user)

    if comment.update(params.expect(comment: [ :body ]))
      redirect_to_discussion destination(comment)
    else
      head :unprocessable_content
    end
  end

  def destroy
    comment = own_comment
    Comment.transaction do
      if comment.replies.exists?
        comment.reactions.destroy_all
        comment.update!(body: "Комментарий удалён", status: "deleted", user: nil)
      else
        comment.destroy!
      end
    end
    redirect_to_discussion destination
  end

  private

  def own_comment
    @post.comments.where(user: current_user).find(params.expect(:id))
  end

  def load_post
    @post = Post.published.materials.find_by!(slug: params.expect(:post_slug))
  end

  def destination(comment = nil)
    return discussion_path(comment, newest: true) if comment

    material_path(@post.rubric.slug, @post.slug, anchor: "comments", shown: params[:shown],
                  sort: params[:sort], thread: params[:thread])
  end
end
