# frozen_string_literal: true

require "test_helper"

module Admin
  # An agent acts for an administrator only after they approve it, signed in on the default domain with
  # a passkey used in the last minutes.
  class AgentAuthorizationTest < ActionDispatch::IntegrationTest
    include AgentSignIn
    include PasskeyDevice

    setup do
      host! Settings.site.default_domain
      Flipper.enable(:mcp_admin)
      add_device_passkey(@admin = admin_users(:admin))
    end

    AgentSignIn::AGENTS.each do |name, agent|
      test "gives #{name} a token once its administrator approves it" do
        sign_in_with_passkey @admin

        get oauth_authorization_path, params: authorization_request(agent)
        assert_select "body", text: /#{Regexp.escape(URI(agent.redirect_uri).host)}/
        assert_select "p", text: Doorkeeper::Application.sole.name

        post oauth_authorization_path, params: authorization_request(agent)
        assert response.location.start_with?("#{agent.redirect_uri}?")
        assert_equal Settings.site.default_origin, authorization_answer["iss"]
        assert_equal "state", authorization_answer["state"]

        token = exchange(agent, authorization_answer["code"])
        assert_equal 1.hour.to_i, token["expires_in"]
        assert_equal "admin", token["scope"]
        assert refresh(agent, token["refresh_token"])["access_token"]
      end
    end

    test "tells agents how to sign in without registering" do
      get "/.well-known/oauth-authorization-server"

      metadata = response.parsed_body
      assert_equal Settings.site.default_origin, metadata["issuer"]
      assert metadata["client_id_metadata_document_supported"]
      assert metadata["authorization_response_iss_parameter_supported"]
      assert_equal [ "none" ], metadata["token_endpoint_auth_methods_supported"]
      assert_equal [ "S256" ], metadata["code_challenge_methods_supported"]
      assert_nil metadata["registration_endpoint"]
    end

    test "returns to the agent's request after signing in" do
      get oauth_authorization_path, params: authorization_request(claude)
      requested = request.url
      assert_redirected_to new_admin_user_session_path
      assert_equal 0, Doorkeeper::Application.count

      sign_in_with_passkey @admin

      assert_redirected_to requested
    end

    test "asks for a passkey when the last one was used too long ago, then returns to the request" do
      sign_in_with_passkey @admin
      travel PasskeyVerification::WINDOW + 1.second

      get oauth_authorization_path, params: authorization_request(claude)
      requested = request.url
      assert_redirected_to new_admin_user_verification_path

      answer, = answer_challenge(@admin, options_admin_user_verification_path)
      post admin_user_verification_path, params: answer
      assert_redirected_to requested
    end

    test "approves nothing without a recent passkey" do
      sign_in @admin

      assert_no_difference -> { Doorkeeper::AccessGrant.count } do
        post oauth_authorization_path, params: authorization_request(claude)
      end

      assert_redirected_to new_admin_user_verification_path
    end

    test "sends an administrator without a passkey to register one" do
      sign_in AdminUser.create!(email: "editor@example.com")

      get oauth_authorization_path, params: authorization_request(claude)

      assert_redirected_to new_admin_user_passkey_path
    end

    test "warns about an agent on the administrator's own computer" do
      sign_in_with_passkey @admin

      get oauth_authorization_path, params: authorization_request(AGENTS[:claude_code])
      assert_select "[role=alert][data-tone=warning]", text: /localhost/

      get oauth_authorization_path, params: authorization_request(claude)
      assert_select "[role=alert][data-tone=warning]", count: 0
    end

    test "warns about an app that returns through a scheme of its own, naming the scheme" do
      app = AgentSignIn::Agent.new("https://app.example/client.json", "com.example.app:/callback")
      publish(client_id: app.client_id, client_name: "App", redirect_uris: [ app.redirect_uri ], token_endpoint_auth_method: "none")
      sign_in_with_passkey @admin

      get oauth_authorization_path, params: authorization_request(app)

      assert_select "[role=alert][data-tone=warning]", text: /com\.example\.app:/
    end

    test "tells the agent when it is denied" do
      sign_in_with_passkey @admin

      delete oauth_authorization_path, params: authorization_request(claude)

      assert response.location.start_with?(claude.redirect_uri)
      assert_equal "access_denied", authorization_answer["error"]
      assert_equal Settings.site.default_origin, authorization_answer["iss"]
    end

    test "never sends an answer to an address the agent did not publish" do
      sign_in_with_passkey @admin

      get oauth_authorization_path, params: authorization_request(claude, redirect_uri: "https://intruder.example/callback")

      assert_nil response.location
      assert_select "[role=alert][data-tone=destructive]"
    end

    test "refuses an agent whose metadata document is not there" do
      sign_in_with_passkey @admin

      get oauth_authorization_path, params: authorization_request(claude, client_id: "https://intruder.example/agent.json")

      assert_response :unauthorized
      assert_equal 0, Doorkeeper::Application.count
    end

    test "gives no token for another resource, or without naming one" do
      sign_in_with_passkey @admin

      [ "#{Settings.site.default_origin}/mcp", nil ].each do |resource|
        get oauth_authorization_path, params: authorization_request(claude, resource:)

        assert_equal "invalid_target", authorization_answer["error"]
      end
    end

    test "gives no code to an agent that skips PKCE" do
      sign_in_with_passkey @admin

      get oauth_authorization_path, params: authorization_request(claude, code_challenge: nil, code_challenge_method: nil)

      assert_equal "invalid_request", authorization_answer["error"]
    end

    test "keeps only hashes of the tokens it gives" do
      sign_in_with_passkey @admin

      token = approve(claude)

      stored = Doorkeeper::AccessToken.sole
      assert_not_equal token["access_token"], stored.token
      assert_not_equal token["refresh_token"], stored.refresh_token
    end

    test "answers nowhere but on the default domain, while the flag is on" do
      host! TEST_SITE_DOMAIN
      get "/.well-known/oauth-authorization-server"
      assert_response :not_found
      get "/admin/oauth/authorize"
      assert_response :not_found

      host! Settings.site.default_domain
      Flipper.disable(:mcp_admin)
      get "/.well-known/oauth-authorization-server"
      assert_response :not_found
    end

    private

    def claude = AGENTS[:claude]
  end
end
