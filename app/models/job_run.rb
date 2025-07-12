class JobRun < ApplicationRecord
  enum status: { running: 'running', success: 'success', failed: 'failed' }, _suffix: true

  scope :recent, ->(limit = 100) { order(started_at: :desc).limit(limit) }

  def duration_seconds
    duration || (finished_at && started_at ? finished_at - started_at : nil)
  end
end 