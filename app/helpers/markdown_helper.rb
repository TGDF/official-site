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
    # What a page hides from screen readers is decoration, such as the rule beside a section's title.
    fragment.css("[aria-hidden=true]").each(&:remove)
    # Editors space paragraphs apart with empty ones, which carry no text an agent needs.
    fragment.css("p").each { |paragraph| paragraph.remove if paragraph.text.gsub(/[[:space:]]/, "").empty? }
    tidy(fragment)
    ReverseMarkdown.convert(fragment.to_html, github_flavored: true, unknown_tags: :bypass)
                   .gsub(SPACE_BESIDE_WIDE_PUNCTUATION, "").strip
  end

  # The converter spaces emphasis off the text around it so it keeps its meaning, but emphasis
  # next to a full-width mark opens or closes without one, and the space shows as a gap in CJK text.
  WIDE_PUNCTUATION = "[[:punct:]&&[^\\x00-\\x7F]]"
  SPACE_BESIDE_WIDE_PUNCTUATION = /(?<=\*\*|_) (?=#{WIDE_PUNCTUATION})|(?<=#{WIDE_PUNCTUATION}) (?=\*\*|_)/

  private

  # Non-breaking spaces would come out as `&nbsp;`, and emphasis inside a heading adds nothing.
  def tidy(fragment)
    fragment.xpath(".//text()").each { |text| text.content = text.content.tr("\u00A0", " ") }
    fragment.css("h1, h2, h3, h4, h5, h6").each do |heading|
      heading.css("strong, b, em, i").each { |emphasis| emphasis.replace(emphasis.children) }
    end
  end
end
