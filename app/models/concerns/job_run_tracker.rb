module JobRunTracker
  extend ActiveSupport::Concern

  module InstanceMethods
    def perform(*args)
      start_time = Time.current
      job_run = JobRun.create!(job_name: self.class.name, started_at: start_time, status: 'running')

      begin
        super(*args)
        job_run.update!(finished_at: Time.current, status: 'success', duration: Time.current - start_time)
      rescue => e
        job_run.update!(finished_at: Time.current, status: 'failed', duration: Time.current - start_time)
        raise e
      end
    end
  end

  included do
    prepend InstanceMethods
  end
end 