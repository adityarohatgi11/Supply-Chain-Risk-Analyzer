class CreateForecasts < ActiveRecord::Migration[7.2]
  def change
    create_table :forecasts do |t|
      t.date :forecast_date, null: false
      t.string :variable_name, null: false
      t.decimal :forecast_value, null: false
      t.timestamps
    end
    add_index :forecasts, [:forecast_date, :variable_name], unique: true
  end
end 