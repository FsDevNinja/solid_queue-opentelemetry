# solid_queue-opentelemetry

OpenTelemetry metrics instrumentation for [Solid Queue](https://github.com/rails/solid_queue).

This gem provides:

- Queue-level metrics (depth, failed, scheduled, in-progress, blocked, avg wait)
- Job-level histograms (job duration, job wait time)
- ActiveJob subscriber auto-install via Railtie
- Optional `SolidQueueOpenTelemetry::CollectMetricsJob` for periodic queue metrics collection

## Installation

Add to your Gemfile:

```ruby
gem "solid_queue-opentelemetry"
```

Then run:

```bash
bundle install
bin/rails generate solid_queue_open_telemetry:install
```

## OpenTelemetry setup

This gem does not configure exporters for you. Configure your own OpenTelemetry meter provider/exporter in your app.

BetterStack example (optional):

```ruby
require "opentelemetry-metrics-sdk"
require "opentelemetry-exporter-otlp-metrics"

metrics_exporter = OpenTelemetry::Exporter::OTLP::Metrics::MetricsExporter.new(
  endpoint: "https://in-otel.logs.betterstack.com/v1/metrics",
  headers: { "Authorization" => "Bearer #{ENV.fetch("BETTERSTACK_SOURCE_TOKEN")}" }
)

metric_reader = OpenTelemetry::SDK::Metrics::Export::PeriodicMetricReader.new(
  exporter: metrics_exporter,
  export_interval_millis: 30_000
)

meter_provider = OpenTelemetry::SDK::Metrics::MeterProvider.new
meter_provider.add_metric_reader(metric_reader)
OpenTelemetry.meter_provider = meter_provider
```

## Recording queue gauges

Queue gauges are collected when you call:

```ruby
SolidQueueOpenTelemetry::Collector.record_metrics
```

Use a recurring job/cron scheduler to call this every 30 seconds (or your preferred interval).

If using Solid Queue recurring jobs:

```yaml
production:
  solid_queue_metrics:
    class: SolidQueueOpenTelemetry::CollectMetricsJob
    schedule: every 30 seconds
```

## Metrics emitted

- `solid_queue.queue.depth` (gauge, attributes: `queue.name`)
- `solid_queue.jobs.failed` (gauge)
- `solid_queue.jobs.scheduled` (gauge)
- `solid_queue.jobs.in_progress` (gauge)
- `solid_queue.jobs.blocked` (gauge)
- `solid_queue.jobs.avg_wait_time` (gauge)
- `solid_queue.job.duration` (histogram, attributes: `job.class`, `queue.name`, `job.success`)
- `solid_queue.job.wait_time` (histogram, attributes: `job.class`, `queue.name`)

## Configuration

Initializer options:

- `config.solid_queue_open_telemetry.enabled`
- `config.solid_queue_open_telemetry.meter_name`
- `config.solid_queue_open_telemetry.meter_version`
- `config.solid_queue_open_telemetry.metric_prefix`
- `config.solid_queue_open_telemetry.wait_time_sample_size`
- `config.solid_queue_open_telemetry.metrics_job_queue`
- `config.solid_queue_open_telemetry.require_solid_queue_adapter`

## Notes

- Job duration and wait time are recorded from `perform.active_job` notifications.
- Queue-level metrics require Solid Queue tables to exist.
- The gem no-ops when OpenTelemetry is not configured.
