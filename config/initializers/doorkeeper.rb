# frozen_string_literal: true

# The authorization server an administrator's agent signs in with, for the admin MCP endpoint alone.
# An agent is known by the metadata document it publishes (CIMD), so none registers here; whoever it
# claims to be, it gets a token only once a signed-in administrator approves it.
Doorkeeper.configure do
  orm :active_record
  base_controller "ApplicationController"
  resource_owner_authenticator { current_admin_user }

  issuer Settings.site.default_origin
  default_scopes :admin

  use_client_id_metadata_documents scopes: %w[admin]
  # Agents on the administrator's own computer, such as Claude Code, listen on a loopback address.
  allow_http_loopback_redirect_uris true
  # Every agent may answer as a public client, which PKCE protects.
  client_authentication :none
  grant_flows %w[authorization_code]
  force_pkce
  pkce_code_challenge_methods [ "S256" ]

  # A token opens the endpoint it was asked for and no other.
  resource_indicator_validator ->(resources, _client) { resources == [ AdminServer.resource ] }
  require_resource_indicator true

  access_token_expires_in 1.hour
  use_refresh_token
  hash_token_secrets
  allow_token_introspection false
  # Nothing runs on a schedule here, so each new token sweeps away what the earlier ones left.
  after_successful_strategy_response { StaleAuthorizations.delete }

  # An agent learns why it was refused, except when its own address cannot be trusted.
  handle_auth_errors :redirect
end
