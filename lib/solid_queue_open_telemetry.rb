# frozen_string_literal: true

require "active_support"
require "active_support/core_ext/object/blank"
require "active_support/notifications"

require_relative "solid_queue_open_telemetry/version"
require_relative "solid_queue_open_telemetry/configuration"
require_relative "solid_queue_open_telemetry/collector"
require_relative "solid_queue_open_telemetry/active_job_subscriber"
require_relative "solid_queue_open_telemetry/jobs/collect_metrics_job"

module SolidQueueOpenTelemetry
  class << self
    def configure
      yield(configuration)
    end

    def configuration
      @configuration ||= Configuration.new
    end

    def meter
      @meter ||= OpenTelemetry.meter_provider.meter(
        configuration.meter_name,
        version: configuration.meter_version
      )
    end

    def install_subscriber!
      ActiveJobSubscriber.install!
    end

    def logger
      configuration.logger
    end

    def enabled?
      configuration.enabled
    end

    def opentelemetry_configured?
      enabled? &&
        defined?(OpenTelemetry) &&
        OpenTelemetry.respond_to?(:meter_provider) &&
        OpenTelemetry.meter_provider
    rescue StandardError
      false
    end

    def solid_queue_tables_available?
      return false unless defined?(SolidQueue::ReadyExecution)

      SolidQueue::ReadyExecution.table_exists?
    rescue StandardError
      false
    end

    def solid_queue_adapter_active?
      return true unless configuration.require_solid_queue_adapter
      return false unless defined?(ActiveJob::Base)

      ActiveJob::Base.queue_adapter.class.name.downcase.include?("solidqueue") ||
        ActiveJob::Base.queue_adapter.class.name.downcase.include?("solid_queue")
    rescue StandardError
      false
    end

    def safe_log_error(message, error = nil)
      return unless logger

      if error
        logger.error("[SolidQueueOpenTelemetry] #{message}: #{error.class}: #{error.message}")
      else
        logger.error("[SolidQueueOpenTelemetry] #{message}")
      end
    end
  end
end

begin
  require_relative "solid_queue_open_telemetry/railtie"
rescue LoadError
  nil
end
