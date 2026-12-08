class ProjectResult < ApplicationRecord
  KINDS = %w[calculator flagship offer_check].freeze

  belongs_to :project
  belongs_to :post, optional: true

  validates :kind, inclusion: { in: KINDS }
  validates :total_amount, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  # Проверки предложения нумеруются подряд: v1, v2…
  before_create :set_number, if: -> { kind == "offer_check" }

  private

  def set_number
    self.number = ProjectResult.where(project_id: project_id, kind: kind).maximum(:number).to_i + 1
  end
end
