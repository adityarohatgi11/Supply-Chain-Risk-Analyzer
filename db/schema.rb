# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2025_07_12_000200) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "articles", force: :cascade do |t|
    t.bigint "country_id", null: false
    t.string "title"
    t.string "url"
    t.string "source"
    t.text "content"
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "sentiment_score"
    t.index ["country_id"], name: "index_articles_on_country_id"
  end

  create_table "commodity_prices", force: :cascade do |t|
    t.bigint "country_id", null: false
    t.string "commodity", null: false
    t.decimal "price", null: false
    t.date "date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id", "commodity", "date"], name: "index_commodity_prices_on_country_id_and_commodity_and_date", unique: true
    t.index ["country_id"], name: "index_commodity_prices_on_country_id"
  end

  create_table "countries", force: :cascade do |t|
    t.string "name"
    t.string "iso_code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "economic_data", force: :cascade do |t|
    t.bigint "country_id", null: false
    t.string "indicator"
    t.decimal "value"
    t.integer "year"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id", "indicator", "year"], name: "index_economic_data_on_country_id_and_indicator_and_year", unique: true
    t.index ["country_id"], name: "index_economic_data_on_country_id"
  end

  create_table "forecasts", force: :cascade do |t|
    t.date "forecast_date", null: false
    t.string "variable_name", null: false
    t.decimal "forecast_value", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["forecast_date", "variable_name"], name: "index_forecasts_on_forecast_date_and_variable_name", unique: true
  end

  create_table "job_runs", force: :cascade do |t|
    t.string "job_name", null: false
    t.datetime "started_at", null: false
    t.datetime "finished_at"
    t.float "duration"
    t.string "status", default: "running", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_name"], name: "index_job_runs_on_job_name"
    t.index ["started_at"], name: "index_job_runs_on_started_at"
  end

  create_table "risk_scores", force: :cascade do |t|
    t.bigint "country_id", null: false
    t.decimal "score"
    t.date "date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id", "date"], name: "index_risk_scores_on_country_id_and_date", unique: true
    t.index ["country_id"], name: "index_risk_scores_on_country_id"
  end

  add_foreign_key "articles", "countries"
  add_foreign_key "commodity_prices", "countries"
  add_foreign_key "economic_data", "countries"
  add_foreign_key "risk_scores", "countries"
end
