class AddUniqueConstraintToRiskScores < ActiveRecord::Migration[7.2]
  def change
    add_index :risk_scores, [:country_id, :date], unique: true
  end
end
