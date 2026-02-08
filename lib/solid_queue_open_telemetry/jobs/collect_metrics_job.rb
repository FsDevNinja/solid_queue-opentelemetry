# frozen_string_literal: true

if defined?(ActiveJob::Base)
  module SolidQueueOpenTelemetry
    class CollectMetricsJob < ActiveJob::Base
      queue_as { SolidQueueOpenTelemetry.configuration.metrics_job_queue }

      def perform
        Collector.record_metrics
      end
    end
  end
end
