class Viewing < ApplicationRecord
  belongs_to :user
  belongs_to :post

  validates :post_id, uniqueness: { scope: :user_id }

  before_validation { self.viewed_at ||= Time.current }
end
