# frozen_string_literal: true

require "test_helper"

# The stylesheet holds tokens only (docs/design-system.md#tokens): a look is written once, in the
# registry, so CSS gives the tokens their values and nothing else.
class DesignSystem::StylesheetTest < ActiveSupport::TestCase
  STATEMENTS = /\A@(?:import|plugin|source|custom-variant|property)\s/
  SCOPE = /\[data-theme(?:="[a-z]+")?\]|(?:\[data-theme="[a-z]+"\] )?\[data-(?:tone|density)="[a-z]+"\]/
  SCOPES = /\A(?:@theme inline|:root|(?:#{SCOPE})(?:, (?:#{SCOPE}))*)\z/
  MEDIA = /\A@media \((?:prefers-reduced-motion: reduce|width >= (?:48|80|90)rem)\)\z/
  # A scope's values on a dark page, inside the scope they replace.
  DARK = "@variant dark"
  UTILITIES = %w[duration-base duration-slow transition-fill view-transition-* wipe-* wipe-full sweep-* sweep-full sweep-line-* prose-theme cut-fill-* cut-* cut-tl-* cut-br-* cut-bl-* slant-frame slant-band-top-* slant-picture-top-* slant-band-bottom-* slant-picture-bottom-* slant-band-full-*
                 slide-crop-top slide-crop-bottom corner-tl-* corner-br-* corner-size-* hatch reversed ribbon-* ribbon-corner-*].freeze
  KEYFRAMES = [ "@keyframes enter" ].freeze
  # What the browser draws between two pages, which no class can name.
  VIEW_TRANSITION = /\A(?:(?:, )?::view-transition(?:-(?:group|old|new)\((?:\*|[a-z]+)\))?)+\z/
  # Markup the app does not render: rich text arrives wrapped in .trix-content.
  CONTENT = [ ".prose > .trix-content > :first-child", ".prose > .trix-content > :last-child" ].freeze

  test "theme.css declares tokens and their scopes only" do
    offenses = rules(Rails.root.join("app/assets/stylesheets/theme.css").read).filter_map do |selector, body|
      next if selector.match?(STATEMENTS) || (CONTENT + KEYFRAMES).include?(selector) || selector.match?(VIEW_TRANSITION) || selector == "@layer base"
      next if selector.match?(SCOPES) && sets_tokens?(body)
      next if selector.match?(MEDIA) && rules(body).all? { |inner, decls| inner.match?(SCOPES) && sets_tokens?(decls) }
      next if UTILITIES.include?(selector[/\A@utility (\S+)\z/, 1])

      selector
    end

    assert_empty offenses
  end

  private

  def sets_tokens?(body)
    dark = rules(body).filter_map { |selector, inner| inner if selector == DARK }
    (dark.presence || [ body ]).all? { |inner| declarations(inner).all? { it.start_with?("--") } }
  end

  # Top-level rules as [selector, body]; a statement ending in `;` has no body.
  def rules(css)
    css = css.gsub(%r{(?<=\A|\s)/\*.*?\*/}m, "") # not the globs inside `@source` paths
    found = []
    depth = 0
    start = 0
    head = nil
    quote = nil
    css.each_char.with_index do |char, index|
      if quote
        quote = nil if char == quote
        next
      end

      case char
      when '"', "'" then quote = char
      when "{"
        head = css[start...index].strip if depth.zero?
        start = index + 1 if depth.zero?
        depth += 1
      when "}"
        depth -= 1
        if depth.zero?
          found << [ head, css[start...index] ]
          start = index + 1
        end
      when ";"
        if depth.zero?
          found << [ css[start...index].strip, "" ]
          start = index + 1
        end
      end
    end
    found
  end

  def declarations(body) = body.split(";").map(&:strip).reject(&:empty?)
end
