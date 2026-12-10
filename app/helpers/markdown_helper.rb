# frozen_string_literal: true

# Markdown pages and MCP tools answer agents in text only, so an image keeps nothing but its alt text.
module MarkdownHelper
  def markdown(rich_text)
    return "" if rich_text.blank?

    html_markdown(rich_text.body.to_html)
  end

  def html_markdown(html)
    fragment = Nokogiri::HTML5.fragment(html)
    fragment.css("img").each { |image| image.replace(image["alt"].to_s) }
    # Editors space paragraphs apart with empty ones, which carry no text an agent needs.
    fragment.css("p").each { |paragraph| paragraph.remove if paragraph.text.gsub(/[[:space:]]/, "").empty? }
    ReverseMarkdown.convert(fragment.to_html, github_flavored: true, unknown_tags: :bypass).strip
  end
end
