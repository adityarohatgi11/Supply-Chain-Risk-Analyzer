class CreateJobRuns < ActiveRecord::Migration[7.0]
  def change
    create_table :job_runs do |t|
      t.string :job_name, null: false
      t.datetime :started_at, null: false
      t.datetime :finished_at
      t.float :duration
      t.string :status, null: false, default: 'running'

      t.timestamps
    end

    add_index :job_runs, :job_name
    add_index :job_runs, :started_at
  end
end 