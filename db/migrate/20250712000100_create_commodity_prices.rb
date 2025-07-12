class CreateCommodityPrices < ActiveRecord::Migration[7.2]
  def change
    create_table :commodity_prices do |t|
      t.references :country, null: false, foreign_key: true
      t.string :commodity, null: false
      t.decimal :price, null: false
      t.date :date, null: false

      t.timestamps
    end
    add_index :commodity_prices, [:country_id, :commodity, :date], unique: true
  end
end 