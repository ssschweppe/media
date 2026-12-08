class Api::V1::PostsController < Api::V1::BaseController
  LIMIT = 50

  # Лента под проект читателя: ?category=slug&stage=key, ещё ?tag= и ?q=
  def index
    category = Category.find_by!(slug: params[:category]) if params[:category].present?
    posts = Post.recommended_for(category_id: category&.id, stage: params[:stage])
                .includes(:rubric, :category, :tags, :post_stages)
    posts = posts.tagged_with(params[:tag]) if params[:tag].present?
    posts = posts.search(params[:q]) if params[:q].present?

    @posts = posts.limit(LIMIT)
  end

  def show
    @post = Post.published.materials.find_by!(slug: params.expect(:slug))
    @comments = @post.comments.visible.top_level.order(:created_at).includes(:user, replies: :user)
  end
end
