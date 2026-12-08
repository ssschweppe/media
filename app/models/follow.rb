# Подписка на категорию или тег (полиморфная связь)
class Follow < ApplicationRecord
  TARGETS = [ "Category", "ActsAsTaggableOn::Tag" ].freeze

  belongs_to :user
  belongs_to :followable, polymorphic: true

  validates :followable_type, inclusion: { in: TARGETS }
  validates :followable_id, uniqueness: { scope: %i[user_id followable_type] }
end
