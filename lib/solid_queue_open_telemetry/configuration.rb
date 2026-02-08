# frozen_string_literal: true

module SolidQueueOpenTelemetry
  class Configuration
    attr_accessor :enabled,
                  :meter_name,
                  :meter_version,
                  :metric_prefix,
                  :wait_time_sample_size,
                  :metrics_job_queue,
                  :require_solid_queue_adapter,
                  :logger

    def initialize
      @enabled = true
      @meter_name = "solid_queue"
      @meter_version = SolidQueueOpenTelemetry::VERSION
      @metric_prefix = "solid_queue"
      @wait_time_sample_size = 100
      @metrics_job_queue = :default
      @require_solid_queue_adapter = true
      @logger = if defined?(Rails) && Rails.respond_to?(:logger)
                  Rails.logger
                end
    end
  end
end
