# «Полезно» на посте или ответе (полиморфная связь)
class Reaction < ApplicationRecord
  KINDS = %w[useful].freeze
  TARGETS = %w[Post Answer Comment].freeze

  belongs_to :user
  belongs_to :reactable, polymorphic: true, counter_cache: true

  validates :reactable_type, inclusion: { in: TARGETS }
  validates :kind, inclusion: { in: KINDS }, uniqueness: { scope: %i[user_id reactable_type reactable_id] }
end
