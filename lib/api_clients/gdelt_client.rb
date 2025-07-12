require 'faraday'
require 'json'

module ApiClients
  class GdeltClient
    BASE_URL = 'https://api.gdeltproject.org/api/v2/doc/doc'

    # Fetch articles from GDELT
    # Arguments:
    #   query:        Search keywords (String)
    #   country_code: ISO-3 country code (optional)
    #   exact_date:   Date object or YYYY-MM-DD string; if supplied we use the
    #                 `filter=EXACTDATE:YYYYMMDD` param which is far more reliable
    #                 than the `sourcecountry` filter.
    def self.get_articles(query:, country_code: nil, exact_date: nil)
      params = {
        query: query,
        mode: 'artlist',
        format: 'json',
        maxpoints: 250, # higher cap for back-fill
        sort: 'datedesc'
      }

      # Country filtering via query string is flaky. If we have a country code
      # *and* are NOT using exact_date (which already partitions the search), we
      # still append sourcecountry. For back-fill we rely solely on EXACTDATE.
      if country_code && exact_date.nil?
        params[:query] += " sourcecountry:#{country_code}"
      end

      if exact_date
        # GDELT expects YYYYMMDD with no separators
        date_str = exact_date.is_a?(String) ? exact_date.delete('-') : exact_date.strftime('%Y%m%d')
        params[:filter] = "EXACTDATE:#{date_str}"
      end
       
      Rails.logger.info "GDELT API Request: #{BASE_URL} with params: #{params.inspect}"
      
      response = Faraday.get(BASE_URL, params)
      
      Rails.logger.info "GDELT API Response Status: #{response.status}"
      Rails.logger.info "GDELT API Response Body (first 200 chars): #{response.body[0..200]}"
      
      if response.status == 200
        begin
          parsed_response = JSON.parse(response.body)
          articles = parsed_response['articles'] || []
          Rails.logger.info "GDELT API: Successfully parsed #{articles.length} articles"
          articles
        rescue JSON::ParserError => e
          Rails.logger.error "GDELT API JSON Parse Error: #{e.message}"
          Rails.logger.error "Response body: #{response.body}"
          []
        end
      else
        Rails.logger.error "GDELT API Error: HTTP #{response.status}"
        Rails.logger.error "Response body: #{response.body}"
        []
      end
    rescue Faraday::Error => e
      Rails.logger.error "GDELT API Network Error: #{e.message}"
      []
    end
  end
end 