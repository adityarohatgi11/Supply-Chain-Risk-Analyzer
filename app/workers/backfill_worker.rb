class BackfillWorker
  include Sidekiq::Worker

  # Perform a one-time historical backfill so the dashboard & VAR model have enough data.
  # Defaults to last 6 months.
  # @param start_date [String] - YYYY-MM-DD
  # @param end_date   [String] - YYYY-MM-DD
  def perform(start_date = 6.months.ago.to_date.to_s, end_date = Date.yesterday.to_s)
    start_date = Date.parse(start_date)
    end_date   = Date.parse(end_date)

    Rails.logger.info("Starting backfill from #{start_date} to #{end_date}")

    (start_date..end_date).each do |day|
      Rails.logger.info("Backfill for #{day}")

      # 1. Ingest news for that exact day
      NewsIngestionWorker.new.perform(day.to_s)
      sleep 0.2 # be polite to GDELT

      # 2. Calculate risk scores using just-ingested articles
      RiskCalculationWorker.new.perform(day.to_s)
    end

    # 3. Fetch macro-economic data (latest years only once)
    EconomicDataWorker.new.perform

    # 4. Run forecasting now that data exists
    ForecastingWorker.new.perform

    Rails.logger.info("Historical backfill completed")
  end
end 