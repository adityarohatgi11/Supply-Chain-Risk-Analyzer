class EconomicDataWorker
  include Sidekiq::Worker
  include JobRunTracker

  def perform
    Rails.logger.info "Starting economic data ingestion"
    
    Country.find_each do |country|
      Rails.logger.info "Fetching economic data for #{country.name}"
      
      # Fetch different economic indicators
      indicators = [
        ApiClients::WorldBankClient::GDP_PER_CAPITA_INDICATOR,
        ApiClients::WorldBankClient::INFLATION_INDICATOR,
        ApiClients::WorldBankClient::UNEMPLOYMENT_INDICATOR,
        ApiClients::WorldBankClient::CURRENT_ACCOUNT_INDICATOR
      ]
      
      indicators.each do |indicator|
        data_points = ApiClients::WorldBankClient.get_economic_data(
          country_code: country.iso_code,
          indicator: indicator
        )
        
        data_points.each do |data_point|
          next unless data_point['value'] && data_point['date']
          
          EconomicDatum.find_or_create_by(
            country: country,
            indicator: indicator,
            year: data_point['date'].to_i
          ) do |economic_datum|
            economic_datum.value = data_point['value']
          end
        end
      end
    end
    
    Rails.logger.info "Economic data ingestion completed"
  end
end 