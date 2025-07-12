class CommodityPrice < ApplicationRecord
  belongs_to :country

  validates :commodity, :price, :date, presence: true
  validates :price, numericality: true

  scope :for_commodity, ->(commodity) { where(commodity: commodity) }
  scope :for_date, ->(date) { where(date: date) }
end 