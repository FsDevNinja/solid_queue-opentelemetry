# frozen_string_literal: true

require "time"

module SolidQueueOpenTelemetry
  module ActiveJobSubscriber
    EVENT_NAME = "perform.active_job"

    class << self
      def install!
        return if @installed

        ActiveSupport::Notifications.subscribe(EVENT_NAME) do |event|
          handle_event(event)
        end

        @installed = true
      end

      def handle_event(event)
        return unless SolidQueueOpenTelemetry.opentelemetry_configured?
        return unless SolidQueueOpenTelemetry.solid_queue_adapter_active?

        job = event.payload[:job]
        return if job.nil?

        duration_seconds = event.duration / 1000.0
        success = event.payload[:exception_object].nil?

        Collector.record_job_duration(
          job_class: job.class.name,
          queue_name: job.queue_name,
          duration_seconds: duration_seconds,
          success: success
        )

        record_wait_time(job)
      rescue StandardError => e
        SolidQueueOpenTelemetry.safe_log_error("Failed to handle ActiveJob event", e)
      end

      private

      def record_wait_time(job)
        return unless job.respond_to?(:enqueued_at)
        return if job.enqueued_at.blank?

        enqueued_time = job.enqueued_at.is_a?(Time) ? job.enqueued_at : Time.parse(job.enqueued_at.to_s)
        wait_seconds = Time.current - enqueued_time
        return if wait_seconds.negative?

        Collector.record_job_wait_time(
          job_class: job.class.name,
          queue_name: job.queue_name,
          wait_seconds: wait_seconds.to_f
        )
      end
    end
  end
end
