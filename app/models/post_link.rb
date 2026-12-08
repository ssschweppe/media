class PostLink < ApplicationRecord
  MAX_PER_POST = 2

  belongs_to :post
  belongs_to :linked_post, class_name: "Post"

  validates :linked_post_id, uniqueness: { scope: :post_id }, comparison: { other_than: :post_id }
  validate :links_limit, on: :create

  private

  def links_limit
    errors.add(:base, :too_many_links) if PostLink.where(post_id: post_id).count >= MAX_PER_POST
  end
end
