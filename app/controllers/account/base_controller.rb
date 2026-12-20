class Account::BaseController < ApplicationController
  before_action :authenticate_user!
  helper_method :saved_posts, :questions

  private

  def saved_posts
    ids = CollectionItem.where(collection: current_user.collections, item_type: "Post").select(:item_id)
    Post.published.materials.where(id: ids)
  end

  def questions
    current_user.posts.questions
  end
end
