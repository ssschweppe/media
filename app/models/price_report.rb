# Запись базы цен. Всегда анонимна: автор нигде не показывается
class PriceReport < ApplicationRecord
  ORIGINS = %w[reader public].freeze
  STATUSES = %w[pending approved rejected].freeze
  # Сравнение показываем только по выборке не меньше этой
  MIN_SAMPLE = 10

  belongs_to :user, optional: true
  belongs_to :project, optional: true
  belongs_to :category

  validates :origin, inclusion: { in: ORIGINS }
  validates :status, inclusion: { in: STATUSES }
  validates :source_url, presence: true, if: -> { origin == "public" }
  validates :budget_actual, presence: true, numericality: { only_integer: true, greater_than: 0, allow_nil: true }
  validates :budget_planned, :weeks_planned, :weeks_actual,
            numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :year, presence: true, numericality: { only_integer: true, greater_than: 2000, allow_nil: true }

  scope :approved, -> { where(status: "approved") }

  # Сводка по категории: вилка и середина, либо только количество, если данных мало
  def self.summary_for(category)
    reports = approved.where(category: category)
    count = reports.count
    return { count: count, enough: false } if count < MIN_SAMPLE

    budgets = reports.pluck(:budget_actual)
    weeks = reports.where.not(weeks_actual: nil).pluck(:weeks_actual)

    {
      count: count,
      enough: true,
      budget_min: budgets.min,
      budget_median: median(budgets),
      budget_max: budgets.max,
      weeks_median: median(weeks)
    }
  end

  def self.median(values)
    return if values.empty?

    sorted = values.sort
    middle = sorted.size / 2
    sorted.size.odd? ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2
  end
end
