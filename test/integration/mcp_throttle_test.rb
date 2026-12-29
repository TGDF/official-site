# frozen_string_literal: true

require "test_helper"

class McpThrottleTest < ActionDispatch::IntegrationTest
  setup do
    Flipper.enable(:mcp)
    @store = Rack::Attack.cache.store
    Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
  end

  teardown do
    Rack::Attack.cache.store = @store
  end

  test "limits each client to 60 requests a minute" do
    freeze_time # Rack::Attack counts by clock minute, so the requests stay within one.
    60.times { assert_equal 200, list_tools_from("203.0.113.1") }

    assert_equal 429, list_tools_from("203.0.113.1")
    assert_equal 200, list_tools_from("203.0.113.2")
  end

  test "counts signing an agent in and calling the admin endpoint together" do
    Flipper.enable(:mcp_admin)
    host! Settings.site.default_domain
    freeze_time
    30.times do
      post "/admin/oauth/token", env: { "REMOTE_ADDR" => "203.0.113.1" }
      post "/mcp/admin", env: { "REMOTE_ADDR" => "203.0.113.1" }
      assert_response :unauthorized
    end

    [ "/admin/oauth/token", "/mcp/admin" ].each do |path|
      post path, env: { "REMOTE_ADDR" => "203.0.113.1" }
      assert_response :too_many_requests
    end

    post "/admin/oauth/token.json", env: { "REMOTE_ADDR" => "203.0.113.1" }
    assert_response :not_found
  end

  private

  def list_tools_from(client)
    post "/mcp", params: { jsonrpc: "2.0", id: 1, method: "tools/list" }.to_json,
                 headers: { "Content-Type" => "application/json", "Accept" => "application/json, text/event-stream" },
                 env: { "REMOTE_ADDR" => client }
    response.status
  end
end
