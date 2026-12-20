class Admin::CommentsController < Admin::BaseController
  helper_method :discussion_path

  def index
    scope = Comment.where.not(status: "deleted").includes(:user, :parent, post: :rubric).order(created_at: :desc, id: :desc)
    scope = scope.where(status: params[:status]) if %w[visible hidden].include?(params[:status])
    if params[:q].present?
      term = params[:q].to_s.strip.downcase
      posts = Post.search(term).or(Post.where("slug LIKE ?", "%#{Post.sanitize_sql_like(term)}%"))
      scope = scope.where(post_id: posts.select(:id))
    end
    @comments = paginate(scope)
  end

  def update
    comment = Comment.where.not(status: "deleted").find(params.expect(:id))
    comment.update!(status: comment.hidden? ? "visible" : "hidden")
    if params[:from] == "queue"
      target = params[:status].present? ? params[:nearby].to_i : comment.id
      anchor = target.positive? ? "row-#{target}" : "queue"
      redirect_to admin_comments_path(params.permit(:status, :q, :page).merge(anchor: anchor)), status: :see_other
    else
      redirect_to_discussion discussion_path(comment, newest: params[:sort] == "new")
    end
  end
end
