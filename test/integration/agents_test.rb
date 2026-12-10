# frozen_string_literal: true

require "test_helper"

class AgentsTest < ActionDispatch::IntegrationTest
  test "lists the pages the year shows at their Markdown addresses" do
    get "/llms.txt"

    assert_equal "text/plain", response.media_type
    assert_includes response.body, "- [首頁](http://#{TEST_SITE_DOMAIN}/index.md)"
    assert_includes response.body, "- [議程表](http://#{TEST_SITE_DOMAIN}/agenda.md)"
    assert_not_includes response.body, "night_market.md"
    assert_not_includes response.body, "## MCP"
  end

  test "adds the MCP endpoints while MCP is on" do
    Flipper.enable(:mcp)

    get "/llms.txt"

    assert_includes response.body, "- [本年度 MCP](http://#{TEST_SITE_DOMAIN}/mcp): tickets, agenda"
    assert_includes response.body, "(https://#{Settings.site.default_domain}/mcp)"
  end

  test "catalogs the MCP endpoint with llms.txt as its documentation" do
    Flipper.enable(:mcp)

    get "/.well-known/api-catalog"

    assert_equal %(application/linkset+json; profile="https://www.rfc-editor.org/info/rfc9727"), response.media_type
    assert_equal({ "linkset" => [ { "anchor" => "http://#{TEST_SITE_DOMAIN}/mcp",
                                    "service-doc" => [ { "href" => "http://#{TEST_SITE_DOMAIN}/llms.txt",
                                                         "type" => "text/plain" } ] } ] },
                 JSON.parse(response.body))

    head "/.well-known/api-catalog"
    assert_equal %(<http://#{TEST_SITE_DOMAIN}/.well-known/api-catalog>; rel="api-catalog"), response.headers["Link"]
  end

  test "catalogs nothing while MCP is off" do
    get "/.well-known/api-catalog"

    assert_equal({ "linkset" => [] }, JSON.parse(response.body))
  end
end
