# frozen_string_literal: true

require_relative "test_helper"

class ConfigurationTest < Minitest::Test
  def setup
    SolidQueueOpenTelemetry.instance_variable_set(:@configuration, nil)
    SolidQueueOpenTelemetry.instance_variable_set(:@meter, nil)
  end

  def test_default_configuration
    config = SolidQueueOpenTelemetry.configuration

    assert_equal true, config.enabled
    assert_equal "solid_queue", config.meter_name
    assert_equal "solid_queue", config.metric_prefix
    assert_equal 100, config.wait_time_sample_size
    assert_equal :default, config.metrics_job_queue
    assert_equal true, config.require_solid_queue_adapter
  end
end
