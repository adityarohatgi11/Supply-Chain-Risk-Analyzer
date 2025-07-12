class Api::V1::RiskScoresController < ApplicationController
  before_action :set_risk_score, only: [:show]
  
  # GET /api/v1/risk_scores
  def index
    @risk_scores = RiskScore.includes(:country)
                           .where('date >= ?', params[:start_date] || 30.days.ago)
                           .order(:date, :country_id)
    
    if params[:country_id]
      @risk_scores = @risk_scores.where(country_id: params[:country_id])
    end
    
    render json: {
      status: 'success',
      data: @risk_scores.map do |score|
        {
          id: score.id,
          country: {
            id: score.country.id,
            name: score.country.name,
            iso_code: score.country.iso_code
          },
          score: score.score.to_f,
          date: score.date,
          updated_at: score.updated_at
        }
      end,
      meta: {
        total_count: @risk_scores.count,
        start_date: params[:start_date] || 30.days.ago.to_date,
        end_date: Date.current
      }
    }
  end
  
  # GET /api/v1/risk_scores/:id
  def show
    render json: {
      status: 'success',
      data: {
        id: @risk_score.id,
        country: {
          id: @risk_score.country.id,
          name: @risk_score.country.name,
          iso_code: @risk_score.country.iso_code
        },
        score: @risk_score.score.to_f,
        date: @risk_score.date,
        created_at: @risk_score.created_at,
        updated_at: @risk_score.updated_at
      }
    }
  end
  
  # GET /api/v1/risk_scores/latest
  def latest
    @latest_scores = RiskScore.includes(:country)
                             .where(date: Date.current)
                             .order(score: :desc)
    
    render json: {
      status: 'success',
      data: @latest_scores.map do |score|
        {
          country: {
            id: score.country.id,
            name: score.country.name,
            iso_code: score.country.iso_code
          },
          score: score.score.to_f,
          date: score.date,
          risk_level: case score.score
                     when 0..30 then 'Low'
                     when 30..60 then 'Medium'
                     else 'High'
                     end
        }
      end,
      meta: {
        date: Date.current,
        total_countries: @latest_scores.count
      }
    }
  end
  
  # GET /api/v1/risk_scores/trends
  def trends
    days = (params[:days] || 30).to_i
    start_date = Date.current - days.days
    
    @trends = RiskScore.includes(:country)
                      .where('date >= ?', start_date)
                      .order(:country_id, :date)
                      .group_by(&:country)
    
    trends_data = @trends.map do |country, scores|
      {
        country: {
          id: country.id,
          name: country.name,
          iso_code: country.iso_code
        },
        trend_data: scores.map do |score|
          {
            date: score.date,
            score: score.score.to_f
          }
        end,
        current_score: scores.last&.score&.to_f,
        average_score: scores.map(&:score).map(&:to_f).sum / scores.length,
        trend_direction: scores.length > 1 ? 
          (scores.last.score > scores.first.score ? 'increasing' : 'decreasing') : 'stable'
      }
    end
    
    render json: {
      status: 'success',
      data: trends_data,
      meta: {
        period_days: days,
        start_date: start_date,
        end_date: Date.current
      }
    }
  end
  
  private
  
  def set_risk_score
    @risk_score = RiskScore.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      status: 'error',
      message: 'Risk score not found'
    }, status: :not_found
  end
end
