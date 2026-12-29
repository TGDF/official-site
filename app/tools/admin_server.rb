# frozen_string_literal: true

# The MCP server administrators sign their agents in to. It lives on the default domain, where
# passkeys do, and serves every year with the tools of the public server, reading what an administrator may.
module AdminServer
  TOOLS = [ AdminTicketsTool, AdminAgendaTool, AdminSpeakersTool, AdminNewsTool, CodeOfConductTool ].freeze
  SCOPES = %w[admin].freeze

  # The address agents connect to, which names the audience of their tokens.
  def self.resource = "#{Settings.site.default_origin}/mcp/admin"

  # Where an agent that comes without a token signs in.
  def self.metadata
    MCP::Server::OAuth::ProtectedResourceMetadata.new(
      resource:, authorization_servers: [ Settings.site.default_origin ], scopes_supported: SCOPES, resource_name: "TGDF Admin"
    )
  end

  # An answer to one administrator is not to be kept for another.
  def self.build = PublicServer.build(site: nil, tools: TOOLS, cache_scope: "private")
end
