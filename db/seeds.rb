# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
Country.find_or_create_by!(name: 'United States', iso_code: 'USA')
Country.find_or_create_by!(name: 'China', iso_code: 'CHN')
Country.find_or_create_by!(name: 'Japan', iso_code: 'JPN')
Country.find_or_create_by!(name: 'Germany', iso_code: 'DEU')
Country.find_or_create_by!(name: 'India', iso_code: 'IND')
