# frozen_string_literal: true

# The MCP server administrators sign their agents in to. It lives on the default domain, where
# passkeys do, and serves every year.
module AdminServer
  PATH = "/mcp/admin"

  # The address agents connect to, which names the audience of their tokens.
  def self.resource = "#{Settings.site.default_origin}#{PATH}"
end
