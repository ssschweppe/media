class CollectionItem < ApplicationRecord
  TARGETS = %w[Post Answer].freeze

  belongs_to :collection
  belongs_to :item, polymorphic: true

  validates :item_type, inclusion: { in: TARGETS }
  validates :item_id, uniqueness: { scope: %i[collection_id item_type] }
  validates :note, length: { maximum: 200 }
end
