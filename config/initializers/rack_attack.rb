# frozen_string_literal: true

# Each entry that turns a credential into a session: passkey sign-in, an enrollment link and
# the passkey check before a sensitive change.
sign_in_paths = %r{\A/admin/(sign_in|enrollments/[^/]+|verification)\z}

# Counted per client IP as Rails resolves it, so the trusted proxies are configured in one place.
Rack::Attack.throttle("admin/sign_in", limit: 20, period: 1.hour) do |req|
  ActionDispatch::Request.new(req.env).remote_ip if sign_in_paths.match?(req.path) && !req.get?
end

# Anyone may reach the MCP endpoints and ask for a token; this keeps one client from taking the server for itself.
agent_paths = %w[/mcp /mcp/admin /admin/oauth/token]

Rack::Attack.throttle("mcp", limit: 60, period: 1.minute) do |req|
  ActionDispatch::Request.new(req.env).remote_ip if agent_paths.include?(req.path)
end

ActiveSupport::Notifications.subscribe("rack.attack") do |_name, _start, _finish, _request_id, payload|
  Rails.logger.tagged("Rack::Attack") do
    Rails.logger.warn("Throttled #{payload[:request].env['rack.attack.match_discriminator']}")
  end
end
