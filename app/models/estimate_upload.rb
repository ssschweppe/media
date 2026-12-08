# Загруженная смета на анализ. Видит только владелец проекта.
# Сам анализ нейросетью пока не подключён
class EstimateUpload < ApplicationRecord
  STATUSES = %w[pending done failed].freeze

  belongs_to :project

  mount_uploader :file, EstimateUploader

  validates :status, inclusion: { in: STATUSES }
end
