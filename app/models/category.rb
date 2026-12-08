class Category < ApplicationRecord
  # Категорию с постами, проектами или ценами удалить нельзя, как и рубрику
  has_many :posts, dependent: :restrict_with_error
  has_many :projects, dependent: :restrict_with_error
  has_many :price_reports, dependent: :restrict_with_error
  has_many :checklist_blocks, dependent: :restrict_with_error
  has_many :follows, as: :followable, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: SLUG_FORMAT, message: :slug_format }
  validates :position, numericality: { only_integer: true }

  scope :ordered, -> { order(:position, :name) }
end
