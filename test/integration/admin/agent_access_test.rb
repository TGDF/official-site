# frozen_string_literal: true

require "test_helper"

module Admin
  # The admin MCP endpoint answers an agent only with a token its administrator approved for it.
  class AgentAccessTest < ActionDispatch::IntegrationTest
    include AgentSignIn
    include PasskeyDevice

    setup do
      host! Settings.site.default_domain
      Flipper.enable(:mcp_admin)
      add_device_passkey(@admin = admin_users(:admin))
      sign_in_with_passkey @admin
      @token = approve(agent)
    end

    test "serves every year's public tools to an approved agent, for it alone to keep" do
      list_tools(@token)

      assert_response :ok
      assert_equal %w[events tickets agenda speakers news code_of_conduct], response.parsed_body.dig("result", "tools").pluck("name")
      assert_equal "private", response.parsed_body.dig("result", "cacheScope")
    end

    test "tells an agent without a token where to sign in" do
      list_tools(nil)

      assert_response :unauthorized
      metadata_url = response.headers["WWW-Authenticate"][/resource_metadata="([^"]+)"/, 1]
      get metadata_url
      assert_equal AgentSignIn::RESOURCE, response.parsed_body["resource"]
      assert_equal [ Settings.site.default_origin ], response.parsed_body["authorization_servers"]
    end

    test "refuses a made-up token" do
      list_tools("access_token" => "made-up")

      assert_response :unauthorized
    end

    test "refuses a token after an hour, and takes the one it is refreshed for" do
      travel 1.hour + 1.second
      list_tools(@token)
      assert_response :unauthorized

      list_tools(refresh(agent, @token["refresh_token"]))
      assert_response :ok
    end

    test "refuses a token given for another resource" do
      Doorkeeper::AccessToken.sole.update!(resource: "#{Settings.site.default_origin}/mcp")

      list_tools(@token)

      assert_response :unauthorized
    end

    test "refuses a token whose administrator is no longer active" do
      @admin.update_columns(deactivated_at: Time.current)

      list_tools(@token)

      assert_response :unauthorized
    end

    test "takes a refresh token once the token it brought is used, no more" do
      renewed = refresh(agent, @token["refresh_token"])
      list_tools(renewed)

      assert_equal "invalid_grant", refresh(agent, @token["refresh_token"])["error"]
    end

    test "cuts agents off for good once their administrator is deactivated" do
      AdminUser.create!(email: "successor@example.com", super_admin: true)
      code = approval_code(agent)
      @admin.deactivate
      @admin.reactivate

      assert_cut_off code
    end

    test "cuts agents off once their administrator's sign-in is reset" do
      code = approval_code(agent)
      @admin.reset_sign_in!

      assert_cut_off code
    end

    test "keeps the agents of an administrator who cannot be deactivated" do
      assert_not @admin.deactivate

      list_tools(@token)
      assert_response :ok
    end

    test "cuts an agent off when its code is used a second time, as a stolen one would be" do
      code = approval_code(agent)
      token = exchange(agent, code)

      assert_equal "invalid_grant", exchange(agent, code)["error"]
      list_tools(token)
      assert_response :unauthorized
    end

    test "sweeps away the codes and tokens of earlier days when it gives a new one" do
      renewed = refresh(agent, @token["refresh_token"])
      list_tools(renewed)

      travel StaleAuthorizations::KEPT_FOR + 1.second
      refresh(agent, renewed["refresh_token"])

      assert_equal 0, Doorkeeper::AccessGrant.count
      assert_equal 2, Doorkeeper::AccessToken.count
    end

    test "answers nowhere but on the default domain, while the flag is on" do
      host! TEST_SITE_DOMAIN
      list_tools(@token)
      assert_response :not_found

      host! Settings.site.default_domain
      Flipper.disable(:mcp_admin)
      list_tools(@token)
      assert_response :not_found
    end

    private

    def agent = AGENTS[:claude]

    def assert_cut_off(unused_code)
      list_tools(@token)
      assert_response :unauthorized
      assert_equal "invalid_grant", refresh(agent, @token["refresh_token"])["error"]
      assert_equal "invalid_grant", exchange(agent, unused_code)["error"]
    end

    def list_tools(token)
      post "/mcp/admin", params: { jsonrpc: "2.0", id: 1, method: "tools/list", params: {} }.to_json,
                         headers: { "Content-Type" => "application/json", "Accept" => "application/json, text/event-stream",
                                    "Authorization" => ("Bearer #{token['access_token']}" if token) }.compact
    end
  end
end
