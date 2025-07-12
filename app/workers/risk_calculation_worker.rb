class RiskCalculationWorker
  include Sidekiq::Worker
  include JobRunTracker

  # @param target_date [String, Date, nil] when provided, forwarded to Python script via --date
  def perform(target_date = nil)
    Rails.logger.info "Starting risk calculation worker"
    
    # Run the Python sentiment analysis script
    script_path = Rails.root.join('python_scripts', 'sentiment_analysis.py')
    venv_path = Rails.root.join('python_scripts', 'venv', 'bin', 'activate')
    
    command = "source #{venv_path} && python #{script_path}"
    command += " --date #{target_date}" if target_date
    
    Rails.logger.info "Executing: #{command}"
    
    result = system(command)
    
    if result
      Rails.logger.info "Risk calculation completed successfully"
    else
      Rails.logger.error "Risk calculation failed"
      raise "Python sentiment analysis script failed"
    end
  end
end 