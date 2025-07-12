require 'faraday'
require 'json'

module ApiClients
  class WorldBankClient
    BASE_URL = 'https://api.worldbank.org/v2'

    # GDP per capita (current US$)
    GDP_PER_CAPITA_INDICATOR = 'NY.GDP.PCAP.CD'
    
    # Inflation, consumer prices (annual %)
    INFLATION_INDICATOR = 'FP.CPI.TOTL.ZG'
    
    # Unemployment, total (% of total labor force)
    UNEMPLOYMENT_INDICATOR = 'SL.UEM.TOTL.ZS'
    
    # Current account balance (% of GDP)
    CURRENT_ACCOUNT_INDICATOR = 'BN.CAB.XOKA.GD.ZS'

    def self.get_economic_data(country_code:, indicator:, start_year: nil, end_year: nil)
      start_year ||= Date.current.year - 2
      end_year ||= Date.current.year - 1
      
      url = "#{BASE_URL}/country/#{country_code}/indicator/#{indicator}"
      params = {
        date: "#{start_year}:#{end_year}",
        format: 'json',
        per_page: 100
      }

      Rails.logger.info "World Bank API Request: #{url} with params: #{params.inspect}"
      
      response = Faraday.get(url, params)
      
      Rails.logger.info "World Bank API Response Status: #{response.status}"
      
      if response.status == 200
        begin
          parsed_response = JSON.parse(response.body)
          
          # World Bank API returns an array where the first element is metadata
          # and the second element is the actual data
          if parsed_response.is_a?(Array) && parsed_response.length > 1
            data = parsed_response[1]
            Rails.logger.info "World Bank API: Successfully parsed #{data&.length || 0} data points"
            return data || []
          else
            Rails.logger.error "World Bank API: Unexpected response format"
            return []
          end
        rescue JSON::ParserError => e
          Rails.logger.error "World Bank API JSON Parse Error: #{e.message}"
          return []
        end
      else
        Rails.logger.error "World Bank API Error: HTTP #{response.status}"
        return []
      end
    rescue Faraday::Error => e
      Rails.logger.error "World Bank API Error: #{e.message}"
      []
    end
    
    def self.get_gdp_per_capita(country_code:, start_year: nil, end_year: nil)
      get_economic_data(
        country_code: country_code,
        indicator: GDP_PER_CAPITA_INDICATOR,
        start_year: start_year,
        end_year: end_year
      )
    end
    
    def self.get_inflation_rate(country_code:, start_year: nil, end_year: nil)
      get_economic_data(
        country_code: country_code,
        indicator: INFLATION_INDICATOR,
        start_year: start_year,
        end_year: end_year
      )
    end
    
    def self.get_unemployment_rate(country_code:, start_year: nil, end_year: nil)
      get_economic_data(
        country_code: country_code,
        indicator: UNEMPLOYMENT_INDICATOR,
        start_year: start_year,
        end_year: end_year
      )
    end
    
    def self.get_current_account_balance(country_code:, start_year: nil, end_year: nil)
      get_economic_data(
        country_code: country_code,
        indicator: CURRENT_ACCOUNT_INDICATOR,
        start_year: start_year,
        end_year: end_year
      )
    end
  end
end 