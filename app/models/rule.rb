# Предупреждение: один пункт оставлен, а нужный ему вычеркнут
class Rule < ApplicationRecord
  belongs_to :scenario
  belongs_to :kept_item, class_name: "Item"
  belongs_to :removed_item, class_name: "Item"

  validates :code, presence: true, uniqueness: { scope: :scenario_id }
  validates :message, presence: true
end
