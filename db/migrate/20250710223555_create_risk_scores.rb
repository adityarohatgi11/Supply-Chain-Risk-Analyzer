class CreateRiskScores < ActiveRecord::Migration[7.2]
  def change
    create_table :risk_scores do |t|
      t.references :country, null: false, foreign_key: true
      t.decimal :score
      t.date :date

      t.timestamps
    end
  end
end
