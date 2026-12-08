# Для какой стадии проекта полезен материал
class PostStage < ApplicationRecord
  include ProjectStages

  belongs_to :post

  validates :stage, inclusion: { in: STAGES.keys }, uniqueness: { scope: :post_id }
end
