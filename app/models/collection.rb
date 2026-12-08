class Collection < ApplicationRecord
  belongs_to :user
  has_many :collection_items, -> { order(:position, :created_at) }, dependent: :destroy

  validates :title, presence: true, length: { maximum: 60 }
end
