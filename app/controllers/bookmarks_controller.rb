class BookmarksController < ApplicationController
  before_action :authenticate_user!, except: :create

  def index
    redirect_to account_bookmarks_path
  end

  def create
    post = Post.published.materials.find(params.expect(:post_id))
    unless current_user
      session[:pending_bookmark] = post.id
      return redirect_to new_user_session_path, status: :see_other
    end
    current_user.with_lock do
      list = collection || current_user.collections.create!(title: "Сохранённое")
      list.collection_items.find_or_create_by!(item: post)
    end
    redirect_to material_path(post.rubric.slug, post.slug), status: :see_other
  end

  def destroy
    list = current_user.collections.find_by!(title: "Сохранённое")
    bookmark = list.collection_items.where(item_type: "Post").find(params.expect(:id))
    bookmark.destroy!
    redirect_back allow_other_host: false, fallback_location: bookmarks_path, status: :see_other
  end

  private

  def collection
    current_user.collections.find_by(title: "Сохранённое")
  end
end
