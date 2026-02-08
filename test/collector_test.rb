# frozen_string_literal: true

require_relative "test_helper"

class CollectorTest < Minitest::Test
  def setup
    SolidQueueOpenTelemetry.instance_variable_set(:@configuration, nil)
    SolidQueueOpenTelemetry.instance_variable_set(:@meter, nil)
  end

  def test_records_job_duration_histogram
    SolidQueueOpenTelemetry::Collector.record_job_duration(
      job_class: "ExampleJob",
      queue_name: "default",
      duration_seconds: 0.42,
      success: true
    )

    meter = SolidQueueOpenTelemetry.meter
    histogram = meter.create_instrument(:histogram, "solid_queue.job.duration", "seconds", "", nil)

    assert_equal 1, histogram.records.length
    assert_equal 0.42, histogram.records.first[:value]
    assert_equal "ExampleJob", histogram.records.first[:attributes]["job.class"]
  end
end
