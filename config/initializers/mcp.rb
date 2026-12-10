# frozen_string_literal: true

MCP.configure do |config|
  # A tool that raises answers the client with an internal error and reaches Sentry here, with the
  # tool, action and event the call named.
  config.exception_reporter = ->(exception, _context) { Rails.error.report(exception) }
  # One line per request shows which tools agents read and which calls they get wrong.
  config.instrumentation_callback = lambda do |data|
    Rails.logger.tagged("MCP") { Rails.logger.info(data.slice(:method, :tool_name, :tool_arguments, :error, :duration).to_json) }
  end
end
