# Ответ на вопрос читателя (пост с kind = question)
class Answer < ApplicationRecord
  STATUSES = %w[visible hidden].freeze

  belongs_to :post
  belongs_to :user, optional: true

  has_many :reactions, as: :reactable, dependent: :destroy
  has_many :collection_items, as: :item, dependent: :destroy

  validates :body, presence: true, length: { maximum: 3000 }
  validates :status, inclusion: { in: STATUSES }
  validate :post_is_question, if: :post

  scope :visible, -> { where(status: "visible") }

  def author_name
    return "Редакция" if user&.admin?

    user&.nickname || "Удалённый пользователь"
  end

  def best?
    post.question_detail&.best_answer_id == id
  end

  private

  def post_is_question
    errors.add(:post, :invalid) unless post.question?
  end
end
