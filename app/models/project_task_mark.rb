class ProjectTaskMark < ApplicationRecord
  belongs_to :project
  belongs_to :stage_task

  validates :stage_task_id, uniqueness: { scope: :project_id }

  before_validation { self.done_at ||= Time.current }
end
