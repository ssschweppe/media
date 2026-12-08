# Сценарий интерактива «Что бы мы выкинули»
class Scenario < ApplicationRecord
  belongs_to :post
  # Правила ссылаются на пункты, поэтому удаляются раньше них
  has_many :rules, -> { order(:position) }, dependent: :destroy
  has_many :items, -> { order(:position) }, dependent: :destroy
  has_one :calc_setting, dependent: :destroy
  has_many :scenario_versions, dependent: :destroy
  has_many :analytics_events, dependent: :delete_all

  validates :post_id, uniqueness: true
  validates :customer_name, presence: true
end
