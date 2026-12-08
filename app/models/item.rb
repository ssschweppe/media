# Пункт техзадания в интерактиве
class Item < ApplicationRecord
  SIZES = %w[S M L XL].freeze
  DECISIONS = %w[need later skip].freeze
  SECTIONS = %w[base visible hidden].freeze
  EFFECT_KINDS = %w[neutral risk].freeze

  belongs_to :scenario

  validates :code, presence: true, uniqueness: { scope: :scenario_id }
  validates :title, presence: true
  validates :size, inclusion: { in: SIZES }
  validates :decision, inclusion: { in: DECISIONS }
  validates :section, inclusion: { in: SECTIONS }
  validates :effect_kind, inclusion: { in: EFFECT_KINDS }, allow_nil: true
end
