class Forecast < ApplicationRecord
  validates :forecast_date, :variable_name, :forecast_value, presence: true
  validates :forecast_value, numericality: true

  scope :for_variable, ->(var) { where(variable_name: var) }
  scope :for_date, ->(date) { where(forecast_date: date) }
end 