# frozen_string_literal: true

# The MCP endpoint administrators sign their agents in to, and the document that tells an agent where to
# sign in. Its routes decide which host answers and whether the endpoint is switched on.
class AdminMcpController < McpController
  skip_before_action :require_mcp_host

  def metadata = render(json: AdminServer.metadata.to_h)

  private

  def server = AdminServer.build

  def transport_options
    super.merge(token_verifier: AdminTokenVerifier, required_scopes: AdminServer::SCOPES, resource_metadata: AdminServer.metadata)
  end
end
