class ReactionsController < ApplicationController
  def toggle
    post = Post.published.materials.find_by!(slug: params.expect(:post_slug))
    target = params[:comment_id] ? post.comments.visible.find(params.expect(:comment_id)) : post
    unless current_user
      session[target == post ? :pending_reaction : :pending_comment_reaction] = target.id
      return redirect_to new_user_session_path, status: :see_other
    end

    current_user.with_lock do
      reaction = current_user.reactions.find_or_initialize_by(reactable: target, kind: "useful")
      reaction.persisted? ? reaction.destroy! : reaction.save!
    end
    url = target == post ? material_path(post.rubric.slug, post.slug, anchor: "feedback") : discussion_path(target, newest: params[:sort] == "new")
    redirect_to_discussion url
  end
end
