# frozen_string_literal: true

Sentry.init do |config|
  config.breadcrumbs_logger = %i[active_support_logger http_logger]
  # Errors and traces are the signals we act on; Rails structured logs would
  # add volume without changing what we investigate.
  config.rails.structured_logging.enabled = false
  # Errors the app handles itself, as a mail that could not be sent, reach Sentry through Rails.error.
  config.rails.register_error_subscriber = true
  config.profiles_sample_rate = 1.0
  config.traces_sampler = lambda do |sampling_context|
    next sampling_context[:parent_sampled] unless sampling_context[:parent_sampled].nil?

    transaction_context = sampling_context[:transaction_context]
    next true unless transaction_context[:op].include?("http")
    next false if transaction_context[:name].include?("/status")

    1.0
  end
end
