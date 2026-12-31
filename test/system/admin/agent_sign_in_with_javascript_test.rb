# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  # An administrator adds the admin MCP endpoint to an agent on their computer, which opens the browser.
  class AgentSignInWithJavaScriptTest < JavaScriptSystemTestCase
    include AgentSignIn
    include System::Passkeys

    setup do
      # The server answers on threads of its own, which read the flag from the database.
      Flipper.configuration.default.enable(:mcp_admin)
      on_default_domain
      @authenticator = add_virtual_authenticator
    end

    teardown { @authenticator.remove! }

    test "signs in with a passkey, approves the agent and hands it the code" do
      add_passkey(@authenticator, admin_users(:admin))
      # The agent listens on this computer; the test's own server takes the call in its place.
      redirect_uri = "http://localhost:#{page.server.port}/callback"

      visit oauth_authorization_path(authorization_request(AGENTS[:claude_code], redirect_uri:))
      click_on "使用通行金鑰登入"
      # Reading the page only after the URL changes keeps the query off the page being replaced.
      assert_current_path oauth_authorization_path, ignore_query: true
      assert_text "claude.ai: Claude Code"
      click_on "允許連線"

      assert_current_path "/callback", ignore_query: true
      assert_includes current_url, "code="
    end
  end
end
