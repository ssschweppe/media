# «Мой проект»: приватный профиль задачи читателя
class Project < ApplicationRecord
  include ProjectStages

  belongs_to :user
  belongs_to :category, optional: true

  has_many :project_results, dependent: :destroy
  has_many :project_task_marks, dependent: :destroy
  has_many :stage_tasks, through: :project_task_marks
  has_many :estimate_uploads, dependent: :destroy
  has_many :question_details, dependent: :nullify
  has_many :price_reports, dependent: :nullify

  validates :title, presence: true
  validates :stage, inclusion: { in: STAGES.keys }
  validates :budget_min, :budget_max, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :budget_max, comparison: { greater_than_or_equal_to: :budget_min }, if: -> { budget_min && budget_max }

  # Первый проект становится основным; новый основной снимает отметку со старого
  validates :category, presence: true, on: :account
  validates :budget_min, :budget_max, presence: true, on: :account, unless: :budget_unknown?
  before_validation(if: :new_record?) { self.is_primary = true if user && !Project.exists?(user_id: user.id) }
  before_save :unset_other_primary, if: -> { is_primary && is_primary_changed? }

  # Материалы под этот проект: прочитанное уходит вниз
  def recommended_posts
    seen = user.viewings.pluck(:post_id).to_set
    posts = Post.recommended_for(category_id: category_id, stage: stage).openable.includes(:rubric).to_a
    unseen, read = posts.partition { |post| !seen.include?(post.id) }
    unseen + read
  end

  private

  def unset_other_primary
    Project.where(user_id: user_id, is_primary: true).where.not(id: id).update_all(is_primary: false)
  end
end
