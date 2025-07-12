class ArticlesController < ApplicationController
  def index
    @articles = Article.includes(:country).order(published_at: :desc).limit(50)
    @countries = Country.joins(:articles).group('countries.name').count.sort_by { |_, count| -count }
  end

  def show
    @article = Article.find(params[:id])
  end
end
