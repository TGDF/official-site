# frozen_string_literal: true

# Where an agent starts on a year's site: llms.txt lists its Markdown pages and MCP endpoints, and
# the API catalog (RFC 9727) names the MCP endpoint with llms.txt as its documentation.
class AgentsController < ApplicationController
  API_CATALOG_PROFILE = "https://www.rfc-editor.org/info/rfc9727"

  helper_method :markdown_pages

  def llms
    render formats: :text
  end

  def api_catalog
    response.headers["Link"] = %(<#{api_catalog_url}>; rel="api-catalog")
    render json: { linkset: Flipper.enabled?(:mcp) ? [ mcp_link ] : [] },
           content_type: %(application/linkset+json; profile="#{API_CATALOG_PROFILE}")
  end

  private

  # The pages the navigation shows this year, each at its Markdown address.
  def markdown_pages
    primary_menu_items.select { |item| item.fetch(:visible, true) }.uniq { |item| item[:path] }.map do |item|
      path = item[:path] == root_path ? markdown_index_path(format: :md) : "#{item[:path]}.md"
      [ item[:name], "#{request.base_url}#{path}" ]
    end
  end

  def mcp_link
    { anchor: mcp_url, "service-doc": [ { href: llms_url, type: "text/plain" } ] }
  end
end
