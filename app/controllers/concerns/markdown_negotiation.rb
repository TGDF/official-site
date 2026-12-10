# frozen_string_literal: true

# Agents ask for Markdown with Accept: text/markdown next to */*, which Rails reads as a browser and
# answers with HTML. A page that has a Markdown template answers Markdown when the Accept header
# ranks it above HTML; every other page keeps its HTML. Rails reads a format set here as one the
# URL named and drops Vary, so the answer names Accept itself for caches.
module MarkdownNegotiation
  extend ActiveSupport::Concern

  included do
    before_action :prefer_markdown, unless: -> { params[:format] }
  end

  private

  def prefer_markdown
    return unless markdown_preferred? && lookup_context.exists?(action_name, _prefixes, formats: [ :md ])

    request.format = :md
    response.headers["Vary"] = "Accept"
  end

  def markdown_preferred?
    Mime::Type.parse(request.accept.to_s).find { |type| type == Mime[:md] || type == Mime[:html] } == Mime[:md]
  end
end
