# frozen_string_literal: true

# Calls an MCP server's tools without a request around it.
module McpCalls
  def list(server) = rpc(server, "tools/list").dig("result", "tools")

  def call(server, name, **arguments) = call_result(server, name, **arguments).dig("content", 0, "text")

  def call_result(server, name, **arguments) = rpc(server, "tools/call", name:, arguments:)["result"]

  def rpc(server, method, params = {})
    JSON.parse(server.handle_json({ jsonrpc: "2.0", id: 1, method:, params: }.to_json))
  end
end
