# frozen_string_literal: true

module SolidQueueOpenTelemetry
  module Collector
    class << self
      def record_metrics
        return unless SolidQueueOpenTelemetry.opentelemetry_configured?
        return unless SolidQueueOpenTelemetry.solid_queue_adapter_active?
        return unless SolidQueueOpenTelemetry.solid_queue_tables_available?

        record_queue_depths
        record_job_counts
        record_average_wait_time
      rescue StandardError => e
        SolidQueueOpenTelemetry.safe_log_error("Failed to record queue metrics", e)
      end

      def record_job_duration(job_class:, queue_name:, duration_seconds:, success:)
        return unless SolidQueueOpenTelemetry.opentelemetry_configured?

        job_duration_histogram.record(
          duration_seconds,
          attributes: {
            "job.class" => job_class,
            "queue.name" => queue_name,
            "job.success" => success
          }
        )
      rescue StandardError => e
        SolidQueueOpenTelemetry.safe_log_error("Failed to record job duration", e)
      end

      def record_job_wait_time(job_class:, queue_name:, wait_seconds:)
        return unless SolidQueueOpenTelemetry.opentelemetry_configured?

        job_wait_time_histogram.record(
          wait_seconds,
          attributes: {
            "job.class" => job_class,
            "queue.name" => queue_name
          }
        )
      rescue StandardError => e
        SolidQueueOpenTelemetry.safe_log_error("Failed to record job wait time", e)
      end

      private

      def metric_name(suffix)
        "#{SolidQueueOpenTelemetry.configuration.metric_prefix}.#{suffix}"
      end

      def record_queue_depths
        total_ready = SolidQueue::ReadyExecution.count
        queue_depth_gauge.record(total_ready, attributes: { "queue.name" => "all" })

        SolidQueue::ReadyExecution.group(:queue_name).count.each do |queue_name, count|
          queue_depth_gauge.record(count, attributes: { "queue.name" => queue_name })
        end
      end

      def record_job_counts
        failed_jobs_gauge.record(SolidQueue::FailedExecution.count)
        scheduled_jobs_gauge.record(SolidQueue::ScheduledExecution.count)
        in_progress_gauge.record(SolidQueue::ClaimedExecution.count)
        blocked_jobs_gauge.record(SolidQueue::BlockedExecution.count)
      end

      def record_average_wait_time
        sample_size = SolidQueueOpenTelemetry.configuration.wait_time_sample_size

        ready_executions = SolidQueue::ReadyExecution.order(created_at: :desc).limit(sample_size)
        return if ready_executions.empty?

        total_wait = ready_executions.sum { |execution| Time.current - execution.created_at }
        avg_wait = total_wait / ready_executions.count

        avg_wait_time_gauge.record(avg_wait.to_f)
      end

      def queue_depth_gauge
        @queue_depth_gauge ||= SolidQueueOpenTelemetry.meter.create_instrument(
          :gauge,
          metric_name("queue.depth"),
          "jobs",
          "Number of jobs waiting in queue",
          nil
        )
      end

      def failed_jobs_gauge
        @failed_jobs_gauge ||= SolidQueueOpenTelemetry.meter.create_instrument(
          :gauge,
          metric_name("jobs.failed"),
          "jobs",
          "Number of failed jobs",
          nil
        )
      end

      def scheduled_jobs_gauge
        @scheduled_jobs_gauge ||= SolidQueueOpenTelemetry.meter.create_instrument(
          :gauge,
          metric_name("jobs.scheduled"),
          "jobs",
          "Number of scheduled future jobs",
          nil
        )
      end

      def in_progress_gauge
        @in_progress_gauge ||= SolidQueueOpenTelemetry.meter.create_instrument(
          :gauge,
          metric_name("jobs.in_progress"),
          "jobs",
          "Number of jobs currently being processed",
          nil
        )
      end

      def blocked_jobs_gauge
        @blocked_jobs_gauge ||= SolidQueueOpenTelemetry.meter.create_instrument(
          :gauge,
          metric_name("jobs.blocked"),
          "jobs",
          "Number of jobs blocked by concurrency limits",
          nil
        )
      end

      def avg_wait_time_gauge
        @avg_wait_time_gauge ||= SolidQueueOpenTelemetry.meter.create_instrument(
          :gauge,
          metric_name("jobs.avg_wait_time"),
          "seconds",
          "Average time jobs spend waiting in queue",
          nil
        )
      end

      def job_duration_histogram
        @job_duration_histogram ||= SolidQueueOpenTelemetry.meter.create_instrument(
          :histogram,
          metric_name("job.duration"),
          "seconds",
          "Job execution duration",
          nil
        )
      end

      def job_wait_time_histogram
        @job_wait_time_histogram ||= SolidQueueOpenTelemetry.meter.create_instrument(
          :histogram,
          metric_name("job.wait_time"),
          "seconds",
          "Time job spent waiting before execution",
          nil
        )
      end
    end
  end
end
