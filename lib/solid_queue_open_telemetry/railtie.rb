# frozen_string_literal: true

require "rails/railtie"

module SolidQueueOpenTelemetry
  class Railtie < Rails::Railtie
    config.solid_queue_open_telemetry = ActiveSupport::OrderedOptions.new

    initializer "solid_queue_open_telemetry.configure" do |app|
      SolidQueueOpenTelemetry.configure do |config|
        options = app.config.solid_queue_open_telemetry

        config.enabled = options.enabled unless options.enabled.nil?
        config.meter_name = options.meter_name if options.meter_name
        config.meter_version = options.meter_version if options.meter_version
        config.metric_prefix = options.metric_prefix if options.metric_prefix
        config.wait_time_sample_size = options.wait_time_sample_size if options.wait_time_sample_size
        config.metrics_job_queue = options.metrics_job_queue if options.metrics_job_queue
        config.require_solid_queue_adapter = options.require_solid_queue_adapter unless options.require_solid_queue_adapter.nil?
      end
    end

    initializer "solid_queue_open_telemetry.subscribe" do
      ActiveSupport.on_load(:active_job) do
        SolidQueueOpenTelemetry.install_subscriber!
      end
    end
  end
end
