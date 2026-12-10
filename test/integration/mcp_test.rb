# frozen_string_literal: true

require "test_helper"

class McpTest < ActionDispatch::IntegrationTest
  MODERN_META = {
    "io.modelcontextprotocol/protocolVersion" => "2026-07-28",
    "io.modelcontextprotocol/clientCapabilities" => {},
    "io.modelcontextprotocol/clientInfo" => { name: "test", version: "1" }
  }.freeze

  setup { Flipper.enable(:mcp) }

  test "lists a year host's tools to a bare request, as page bridges send it" do
    rpc("tools/list")

    assert_response :ok
    assert_equal %w[tickets agenda speakers news code_of_conduct], result["tools"].pluck("name")
  end

  test "lists every year and asks for one on the apex" do
    host! Settings.site.default_domain

    rpc("tools/list")

    assert_equal "events", result["tools"].first["name"]
  end

  test "serves the handshake revisions and the stateless one" do
    rpc("initialize", protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "test", version: "1" })
    assert_equal "2025-06-18", result["protocolVersion"]

    rpc("tools/call", { name: "speakers", arguments: {} }, "MCP-Protocol-Version" => "2025-11-25")
    assert_includes result.dig("content", 0, "text"), "範例講者"

    rpc("tools/call", { name: "speakers", arguments: {}, _meta: MODERN_META },
        "MCP-Protocol-Version" => "2026-07-28", "Mcp-Method" => "tools/call", "Mcp-Name" => "speakers")
    assert_includes result.dig("content", 0, "text"), "範例講者"
  end

  test "keeps no stream open" do
    get "/mcp", headers: { "Accept" => "text/event-stream" }

    assert_response :method_not_allowed
  end

  test "refuses browsers on other sites and lets TGDF pages and agents in" do
    rpc("tools/list", {}, "Origin" => "https://evil.example")
    assert_response :forbidden

    rpc("tools/list", {}, "Origin" => "https://#{sites(:other).domain}")
    assert_response :ok
  end

  test "answers nothing on hosts without a year or while switched off" do
    host! "unknown.localhost"
    rpc("tools/list")
    assert_response :not_found

    host! TEST_SITE_DOMAIN
    Flipper.disable(:mcp)
    rpc("tools/list")
    assert_response :not_found
  end

  private

  def rpc(method, params = {}, headers = {})
    post "/mcp", params: { jsonrpc: "2.0", id: 1, method:, params: }.to_json,
                 headers: { "Content-Type" => "application/json", "Accept" => "application/json, text/event-stream" }.merge(headers)
  end

  def result = response.parsed_body["result"]
end
