# «Что сделать на этой стадии»
class StageTask < ApplicationRecord
  include ProjectStages

  belongs_to :post, optional: true
  has_many :project_task_marks, dependent: :destroy

  validates :title, presence: true
  validates :stage, inclusion: { in: STAGES.keys }

  scope :active, -> { where(active: true).order(:position) }
end
