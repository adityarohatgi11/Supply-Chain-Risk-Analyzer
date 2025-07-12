class DashboardController < ApplicationController
  def index
    @latest_risk_scores = RiskScore.includes(:country)
                                  .where(date: Date.current)
                                  .order(score: :desc)
    
    # Build structure: { "Country Name" => [ {date: 'YYYY-MM-DD', score: 48.2}, ... ] }
    @historical_data = {}
    RiskScore.includes(:country)
             .where('date >= ?', 30.days.ago)
             .order(:date)
             .find_each do |rs|
      key = rs.country.name
      @historical_data[key] ||= []
      @historical_data[key] << { date: rs.date, score: rs.score }
    end
    
    @article_stats = {
      total_articles: Article.count,
      processed_articles: Article.where.not(sentiment_score: nil).count,
      countries_with_data: Country.joins(:articles).distinct.count,
      last_updated: RiskScore.maximum(:updated_at)
    }
    
    @recent_articles = Article.includes(:country)
                             .where.not(sentiment_score: nil)
                             .order(published_at: :desc)
                             .limit(10)

    # Commodity prices for the last 30 days, grouped by commodity
    @commodity_prices = CommodityPrice.where('date >= ?', 30.days.ago)
                                      .order(:date)
                                      .group_by(&:commodity)

    # Forecasts for the last 30 days, grouped by variable_name
    @forecasts = Forecast.where('forecast_date >= ?', 30.days.ago)
                        .order(:forecast_date)
                        .group_by(&:variable_name)
  end
  
  def run_analysis
    # Enqueue the risk calculation worker
    RiskCalculationWorker.perform_async
    
    redirect_to dashboard_index_path, notice: 'Risk analysis started! Results will be available shortly.'
  end
  
  def fetch_news
    # Enqueue the news ingestion worker
    NewsIngestionWorker.perform_async
    
    redirect_to dashboard_index_path, notice: 'News fetching started! New articles will be available shortly.'
  end
  
  def fetch_economic_data
    # Enqueue the economic data worker
    EconomicDataWorker.perform_async
    
    redirect_to dashboard_index_path, notice: 'Economic data fetching started! Data will be available shortly.'
  end
  
  def run_forecasting
    # Enqueue the forecasting worker
    ForecastingWorker.perform_async
    
    redirect_to dashboard_index_path, notice: 'Forecasting started! Results will be available shortly.'
  end

  def job_metrics
    metrics = JobRun.recent(100)
    render json: metrics.as_json(only: [:job_name, :duration, :status, :started_at])
  end
end
