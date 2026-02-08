# frozen_string_literal: true

require "rails/generators"

module SolidQueueOpenTelemetry
  module Generators
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def copy_initializer
        template "solid_queue_open_telemetry.rb", "config/initializers/solid_queue_open_telemetry.rb"
      end
    end
  end
end
