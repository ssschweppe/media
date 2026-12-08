class QuestionDetail < ApplicationRecord
  include ProjectStages

  belongs_to :post
  belongs_to :project, optional: true
  belongs_to :best_answer, class_name: "Answer", optional: true
  # Статья редакции, которая выросла из вопроса
  belongs_to :article, class_name: "Post", optional: true

  validates :post_id, uniqueness: true
  validates :stage, inclusion: { in: STAGES.keys }, allow_nil: true
  validate :best_answer_belongs_to_question, if: :best_answer

  # Стадия копируется из проекта в момент отправки вопроса
  before_validation(on: :create) { self.stage ||= project&.stage }

  private

  def best_answer_belongs_to_question
    errors.add(:best_answer, :invalid) if best_answer.post_id != post_id
  end
end
