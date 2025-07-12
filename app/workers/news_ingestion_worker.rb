class NewsIngestionWorker
  include Sidekiq::Worker
  include JobRunTracker

  # @param target_date [String, Date, nil] date in YYYY-MM-DD for back-fill. When nil the worker fetches latest news.
  def perform(target_date = nil)
    Country.find_each do |country|
      Rails.logger.info "Fetching articles for #{country.name}"
      
      articles = ApiClients::GdeltClient.get_articles(
        query: 'geopolitics',
        country_code: country.iso_code,
        exact_date: target_date
      )

      Rails.logger.info "Found #{articles.length} articles for #{country.name}"

      articles.each do |article_data|
        next unless article_data['url'] && article_data['title']
        
        Article.find_or_create_by(url: article_data['url']) do |article|
          article.country = country
          article.title = article_data['title']
          article.source = article_data['domain']
          article.content = article_data['title'] # GDELT doesn't provide full content, just title
          article.published_at = parse_date(article_data['seendate'])
        end
      end
    end
  end

  private

  def parse_date(date_string)
    return Time.current unless date_string
    
    # GDELT date format: YYYYMMDDHHMMSS
    DateTime.strptime(date_string, '%Y%m%d%H%M%S')
  rescue ArgumentError
    Time.current
  end
end 