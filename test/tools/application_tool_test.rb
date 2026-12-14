# frozen_string_literal: true

require "test_helper"

class ApplicationToolTest < ActiveSupport::TestCase
  class FailingTool < ApplicationTool
    self.title = "Failing"
    self.section = :home
    self.description = "Raises on every call."

    def read(**) = raise("broken")
  end

  test "reports a failing call with the tool and year it read" do
    server = MCP::Server.new(name: "test", tools: [ FailingTool.to_mcp(apex: false) ], server_context: { site: sites(:main) })

    report = assert_error_reported(RuntimeError) do
      server.handle_json({ jsonrpc: "2.0", id: 1, method: "tools/call", params: { name: "failing" } }.to_json)
    end

    assert_equal({ mcp_tool: "failing", mcp_action: nil, mcp_event: TEST_SITE_DOMAIN },
                 report.context.slice(:mcp_tool, :mcp_action, :mcp_event))
  end
end
