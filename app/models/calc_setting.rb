class CalcSetting < ApplicationRecord
  belongs_to :scenario

  validates :scenario_id, uniqueness: true
end
