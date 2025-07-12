class EconomicDatum < ApplicationRecord
  belongs_to :country
  
  validates :indicator, presence: true
  validates :year, presence: true
  validates :value, presence: true
  
  scope :for_indicator, ->(indicator) { where(indicator: indicator) }
  scope :for_year, ->(year) { where(year: year) }
  scope :recent, -> { where('year >= ?', Date.current.year - 5) }
end
