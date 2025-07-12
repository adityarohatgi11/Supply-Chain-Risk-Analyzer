class AddSentimentScoreToArticles < ActiveRecord::Migration[7.2]
  def change
    add_column :articles, :sentiment_score, :decimal
  end
end
