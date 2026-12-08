# Кейс редакции по открытым данным
class CaseDetail < ApplicationRecord
  belongs_to :post
  has_many :case_block_marks, dependent: :destroy
  has_many :checklist_blocks, through: :case_block_marks

  validates :post_id, uniqueness: true
  validates :source_url, presence: true, format: { with: %r{\Ahttps?://\S+\z}, allow_blank: true }
  validates :budget_amount, presence: true, numericality: { only_integer: true, greater_than: 0, allow_nil: true }
  validates :budget_initial_amount, :duration_weeks, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
end
