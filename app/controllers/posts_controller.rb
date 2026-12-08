class PostsController < ApplicationController
  # На сайте только опубликованные материалы. Черновики и архив видны в админке.
  # Список можно отфильтровать по тегу: /posts?tag=...
  def index
    @tag = params[:tag].presence
    @posts = Post.published.materials.latest.includes(:rubric, :category, :tags)
    @posts = @posts.tagged_with(@tag) if @tag
  end

  def show
    @post = Post.published.materials.find_by!(slug: params.expect(:slug))
    @comments = @post.comments.top_level.order(:created_at).includes(:user, replies: :user)
  end
end
