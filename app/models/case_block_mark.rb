class CaseBlockMark < ApplicationRecord
  MARKS = %w[yes no unknown].freeze

  belongs_to :case_detail
  belongs_to :checklist_block

  validates :checklist_block_id, uniqueness: { scope: :case_detail_id }
  validates :mark_initial, :mark_final, inclusion: { in: MARKS }
end
