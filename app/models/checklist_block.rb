# Пункт чек-листа проверки сметы. Без категории — общий для всех продуктов.
# Не удаляется, а отключается
class ChecklistBlock < ApplicationRecord
  LEVELS = { "required" => "Обязательно", "recommended" => "Желательно" }.freeze

  belongs_to :category, optional: true
  has_many :case_block_marks, dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true
  validates :title, presence: true
  validates :level, inclusion: { in: LEVELS.keys }

  scope :active, -> { where(active: true).order(:position) }
  # Общие пункты и пункты этого типа продукта
  scope :for_category, ->(category) { active.where(category_id: [ nil, category.id ]) }

  def level_name
    LEVELS[level]
  end
end
