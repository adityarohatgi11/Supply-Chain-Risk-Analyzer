class Country < ApplicationRecord
  has_many :articles, dependent: :destroy
  has_many :risk_scores, dependent: :destroy
  has_many :economic_data, dependent: :destroy
end
