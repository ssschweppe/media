# Обезличенные события интерактива
class AnalyticsEvent < ApplicationRecord
  belongs_to :scenario

  validates :name, presence: true

  before_validation { self.occurred_at ||= Time.current }
end
