class ForecastingWorker
  include Sidekiq::Worker
  include JobRunTracker

  def perform
    Rails.logger.info "Starting forecasting worker"
    
    # Run the Python forecasting script
    script_path = Rails.root.join('python_scripts', 'forecasting_model.py')
    venv_path = Rails.root.join('python_scripts', 'venv', 'bin', 'activate')
    
    command = "source #{venv_path} && python #{script_path}"
    
    Rails.logger.info "Executing: #{command}"
    
    result = system(command)
    
    if result
      Rails.logger.info "Forecasting completed successfully"
    else
      Rails.logger.error "Forecasting failed"
      raise "Python forecasting script failed"
    end
  end
end 