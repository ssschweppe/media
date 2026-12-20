class Comment < ApplicationRecord
  STATUSES = %w[visible hidden deleted].freeze

  has_many :reactions, as: :reactable, dependent: :destroy
  belongs_to :post, counter_cache: true
  belongs_to :user, optional: true

  # Self join: комментарий и ответ на него — записи одной таблицы
  belongs_to :parent, class_name: "Comment", optional: true, inverse_of: :replies
  has_many :replies, -> { order(:created_at) }, class_name: "Comment", foreign_key: :parent_id,
                                                inverse_of: :parent, dependent: :destroy

  validates :body, presence: true, length: { maximum: 2000 }
  validates :status, inclusion: { in: STATUSES }
  validate :parent_is_top_level_of_same_post, if: :parent_id

  scope :visible, -> { where(status: "visible") }
  scope :top_level, -> { where(parent_id: nil) }

  def hidden?
    status == "hidden"
  end

  def editable_by?(reader)
    reader && user_id == reader.id && status == "visible" && created_at > 15.minutes.ago
  end

  def author_name
    return "Автор удалил комментарий" if status == "deleted"
    return "Редакция Терракота" if user&.admin?

    user&.nickname || "Удалённый пользователь"
  end

  private

  # Вложенность только в один уровень
  def parent_is_top_level_of_same_post
    errors.add(:parent, :invalid) if !parent || parent.parent_id.present? || parent.post_id != post_id
  end
end
