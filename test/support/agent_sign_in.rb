# frozen_string_literal: true

# An agent signing in for an administrator, as its metadata document describes it. The documents are
# those the agents published on 2026-12-29, served here in place of the network.
module AgentSignIn
  RESOURCE = "http://example.localhost/mcp/admin"
  VERIFIER = "a" * 43
  Agent = Data.define(:client_id, :redirect_uri)
  AGENTS = {
    claude: Agent.new("https://claude.ai/oauth/mcp-oauth-client-metadata", "https://claude.ai/api/mcp/auth_callback"),
    claude_code: Agent.new("https://claude.ai/oauth/claude-code-client-metadata", "http://localhost:53682/callback"),
    chatgpt: Agent.new("https://chatgpt.com/oauth/client.json", "https://chatgpt.com/connector_platform_oauth_redirect"),
    codex: Agent.new("https://chatgpt.com/oauth/codex/client.json", "http://127.0.0.1:1455/callback")
  }.freeze

  PublishedDocuments = Data.define(:documents) do
    def fetch(url) = documents.fetch(url) { raise Doorkeeper::HttpFetcher::FetchError, "not found" }.to_json
  end

  def self.included(test)
    test.setup do
      publish(*JSON.parse(file_fixture("agent_metadata.json").read, symbolize_names: true))
      Doorkeeper::OAuth::ClientIdMetadataDocument.cache.clear
    end
    test.teardown { Doorkeeper::HttpFetcher.singleton_class.remove_method(:new) }
  end

  def publish(*documents)
    published = PublishedDocuments.new(documents.index_by { it[:client_id] })
    Doorkeeper::HttpFetcher.define_singleton_method(:new) { |*| published }
  end

  def authorization_request(agent, **changes)
    { client_id: agent.client_id, redirect_uri: agent.redirect_uri, response_type: "code", state: "state", resource: RESOURCE,
      code_challenge: Base64.urlsafe_encode64(Digest::SHA256.digest(VERIFIER), padding: false), code_challenge_method: "S256" }
      .merge(changes).compact
  end

  # The signed-in administrator approves the agent, which trades the code it gets for a token.
  def approve(agent) = exchange(agent, approval_code(agent))

  def approval_code(agent)
    post oauth_authorization_path, params: authorization_request(agent)
    authorization_answer.fetch("code")
  end

  def authorization_answer = Rack::Utils.parse_query(URI(response.location).query)

  def exchange(agent, code)
    request_token(agent, grant_type: "authorization_code", code:, redirect_uri: agent.redirect_uri, code_verifier: VERIFIER)
  end

  def refresh(agent, refresh_token) = request_token(agent, grant_type: "refresh_token", refresh_token:)

  def request_token(agent, **params)
    post oauth_token_path, params: { client_id: agent.client_id, resource: RESOURCE, **params }
    response.parsed_body
  end
end
