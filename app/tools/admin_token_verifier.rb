# frozen_string_literal: true

# Tells whose agent holds a token, for as long as the token is for the admin MCP endpoint and that
# administrator is active.
module AdminTokenVerifier
  def self.verify(token)
    access_token = Doorkeeper::AccessToken.by_token(token)
    return unless access_token&.accessible? && access_token.resource == AdminServer.resource

    admin = AdminUser.active.find_by(id: access_token.resource_owner_id)
    return unless admin

    # Using the new token proves it arrived, so the refresh token it replaced is no longer needed.
    access_token.revoke_previous_refresh_token!
    MCP::Server::OAuth::AccessToken.new(
      token:, client_id: access_token.application.uid, scopes: access_token.scopes.to_a,
      expires_at: access_token.expires_at.to_i, subject: admin.id.to_s, resource: access_token.resource
    )
  end
end
