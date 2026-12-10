# frozen_string_literal: true

# Agents ask for Markdown with Accept: text/markdown next to */*, which Rails reads as a browser and
# answers with HTML. A page that has a Markdown template answers Markdown when the Accept header
# ranks it above HTML; every other page keeps its HTML. Rails reads a format set here as one the
# URL named and drops Vary, so the answer names Accept itself for caches.
#
# The HTML of such a page points agents at its Markdown and at the API catalog, in the Link header
# and in <head>.
module MarkdownNegotiation
  extend ActiveSupport::Concern

  included do
    before_action :prefer_markdown, unless: -> { params[:format] }
    helper_method :markdown_alternate_url
  end

  private

  attr_reader :markdown_alternate_url

  def prefer_markdown
    return unless lookup_context.exists?(action_name, _prefixes, formats: [ :md ])

    if markdown_preferred?
      request.format = :md
      response.headers["Vary"] = "Accept"
    else
      link_markdown
    end
  end

  def markdown_preferred?
    Mime::Type.parse(request.accept.to_s).find { |type| type == Mime[:md] || type == Mime[:html] } == Mime[:md]
  end

  def link_markdown
    @markdown_alternate_url = url_for(request.path_parameters.merge(format: :md, only_path: false))
    response.headers["Link"] = [ %(<#{markdown_alternate_url}>; rel="alternate"; type="text/markdown"),
                                 %(<#{api_catalog_url(lang: nil)}>; rel="api-catalog") ].join(", ")
  end
end
