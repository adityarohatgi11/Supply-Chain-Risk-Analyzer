class CreateEconomicData < ActiveRecord::Migration[7.2]
  def change
    create_table :economic_data do |t|
      t.references :country, null: false, foreign_key: true
      t.string :indicator
      t.decimal :value
      t.integer :year

      t.timestamps
    end
    
    add_index :economic_data, [:country_id, :indicator, :year], unique: true
  end
end
