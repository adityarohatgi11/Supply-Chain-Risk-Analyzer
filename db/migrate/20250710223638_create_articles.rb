class CreateArticles < ActiveRecord::Migration[7.2]
  def change
    create_table :articles do |t|
      t.references :country, null: false, foreign_key: true
      t.string :title
      t.string :url
      t.string :source
      t.text :content
      t.datetime :published_at

      t.timestamps
    end
  end
end
