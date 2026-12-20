class PostsController < ApplicationController
  def index
    redirect_to materials_path(params.permit(:tag, :q)), status: :moved_permanently
  end

  def show
    post = Post.published.materials.find_by!(slug: params.expect(:slug))
    redirect_to material_path(post.rubric.slug, post.slug), status: :moved_permanently
  end
end
