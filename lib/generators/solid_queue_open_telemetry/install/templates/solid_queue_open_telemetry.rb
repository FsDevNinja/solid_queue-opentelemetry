# frozen_string_literal: true

Rails.application.configure do
  # Enable/disable metric recording from this gem.
  config.solid_queue_open_telemetry.enabled = true

  # Metric naming.
  config.solid_queue_open_telemetry.meter_name = "solid_queue"
  config.solid_queue_open_telemetry.metric_prefix = "solid_queue"

  # Average wait time query sample size.
  config.solid_queue_open_telemetry.wait_time_sample_size = 100

  # Queue used by SolidQueueOpenTelemetry::CollectMetricsJob.
  config.solid_queue_open_telemetry.metrics_job_queue = :default

  # Prevent recording unless ActiveJob is using Solid Queue.
  config.solid_queue_open_telemetry.require_solid_queue_adapter = true
end
