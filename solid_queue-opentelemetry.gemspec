# frozen_string_literal: true

require_relative "lib/solid_queue_open_telemetry/version"

Gem::Specification.new do |spec|
  spec.name = "solid_queue-opentelemetry"
  spec.version = SolidQueueOpenTelemetry::VERSION
  spec.authors = ["Precision"]
  spec.email = ["engineering@example.com"]

  spec.summary = "OpenTelemetry metrics instrumentation for Solid Queue"
  spec.description = "Collects and records queue-level and job-level OpenTelemetry metrics for apps using Solid Queue."
  spec.homepage = "https://github.com/precision/solid_queue-opentelemetry"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir.chdir(__dir__) do
    Dir["lib/**/*", "README.md", "LICENSE.txt"]
  end

  spec.require_paths = ["lib"]

  spec.add_dependency "activesupport", ">= 7.1"
  spec.add_dependency "solid_queue", ">= 1.0"

  spec.add_development_dependency "minitest", ">= 5.0"
  spec.add_development_dependency "rake", ">= 13.0"
end
