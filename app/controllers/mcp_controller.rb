# frozen_string_literal: true

# The public MCP endpoint: anonymous, read-only and stateless, answering JSON without sessions or streams.
# The apex serves every year and a year host its own. A browser may call it from any TGDF year's pages;
# a client without an Origin, as most agents are, always may.
class McpController < ActionController::API
  before_action :require_mcp_host

  def handle
    status, headers, body = transport.handle_request(request)
    self.status = status
    response.headers.merge!(headers)
    self.response_body = body
  end

  private

  def require_mcp_host
    head :not_found unless Flipper.enabled?(:mcp) && (apex? || site)
  end

  def apex? = request.host == Settings.site.default_domain

  def site = @site ||= Site.find_by(domain: request.host)

  def server = PublicServer.build(site: (site unless apex?))

  def transport = MCP::Server::Transports::StreamableHTTPTransport.new(server, **transport_options)

  def transport_options
    { stateless: true, enable_json_response: true, serve_subscriptions_listen: false,
      allowed_hosts: [ request.host ], allowed_origins: }
  end

  def allowed_origins
    [ Settings.site.default_domain, *Site.pluck(:domain) ].map { |domain| "https://#{domain}" }
  end
end
