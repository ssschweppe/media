class ScenarioVersion < ApplicationRecord
  belongs_to :scenario

  validates :number, presence: true, uniqueness: { scope: :scenario_id }
end
