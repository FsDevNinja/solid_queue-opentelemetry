# frozen_string_literal: true

require "minitest/autorun"
require "active_support/all"
require "ostruct"

module TestOpenTelemetry
  class Instrument
    attr_reader :records

    def initialize
      @records = []
    end

    def record(value, attributes: {})
      @records << { value: value, attributes: attributes }
    end
  end

  class Meter
    def initialize
      @instruments = {}
    end

    def create_instrument(_kind, name, *_rest)
      @instruments[name] ||= Instrument.new
    end
  end

  class MeterProvider
    def initialize
      @meter = Meter.new
    end

    def meter(*_args)
      @meter
    end
  end
end

Object.send(:remove_const, :OpenTelemetry) if defined?(OpenTelemetry)
OpenTelemetry = OpenStruct.new(meter_provider: TestOpenTelemetry::MeterProvider.new)

require_relative "../lib/solid_queue_open_telemetry"
