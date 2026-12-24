# frozen_string_literal: true

require "test_helper"

# A token joins the stylesheet only under an allowed name and only while something is drawn with it
# (docs/design-system.md#token-names).
class DesignSystem::TokenNamesTest < ActiveSupport::TestCase
  test "refuses a name its namespace has no combination for" do
    names = rules({ "color" => %w[role role-on role-state], "text" => %w[category-size] })

    assert_equal %w[color-inverse-foreground color-primary-foreground-hover text-teaser-title],
                 names.offenses(tokens("color-primary-hover", "color-inverse-foreground", "color-primary-foreground-hover",
                                       "text-heading-sm", "text-teaser-title", "z-index-anything"))
  end

  test "lets a pending name wait, and asks to drop it once it is settled" do
    names = rules({ "text" => %w[category-size] }, pending: { "text" => %w[caption label heading-sm] })
    declared = tokens("text-caption", "text-heading-sm")

    assert_empty names.offenses(declared)
    assert_equal %w[text-label text-heading-sm], names.settled(declared)
  end

  test "theme.css names every token by the rules" do
    names = DesignSystem::TokenNames.new(**config.fetch("tokens").transform_keys(&:to_sym))

    assert_empty names.offenses(theme)
    assert_empty names.settled(theme)
  end

  test "theme.css declares no token that nothing uses" do
    declared = theme.names.flat_map { |namespace, names| names.map { "#{namespace}-#{it}" } }

    assert_empty declared - drawn - read
  end

  private

  def rules(names, pending: {})
    parts = { "role" => %w[primary], "on" => "foreground", "state" => "hover", "category" => %w[heading], "size" => %w[sm lg] }
    DesignSystem::TokenNames.new(parts:, names:, pending:)
  end

  def tokens(*names) = DesignSystem::Tokens.parse("@theme inline {\n#{names.map { "  --#{it}: 0;\n" }.join}}")

  def config = JSON.parse(Rails.root.join(DesignSystem::Registry::CONFIG).read)
  def stylesheet = Rails.root.join(DesignSystem::Registry::THEME).read
  def theme = @theme ||= DesignSystem::Tokens.parse(stylesheet)

  # Tokens behind the classes of the registry and of the stylesheet's own `@apply`.
  def drawn
    classes = config.values_at("fragments", "looks").to_json.scan(/[^"\s]+/) + stylesheet.scan(/@apply ([^;]+);/).flatten.flat_map(&:split)
    classes.uniq.flat_map { theme.behind(DesignSystem::Classifier.bare(it).delete_prefix("-")) }
  end

  # Tokens read as variables, in the stylesheet or in a grid's template.
  def read
    sources = Rails.root.glob("app/{components,helpers,views}/**/*.{rb,erb}").map(&:read) << stylesheet
    sources.flat_map { it.scan(/var\(--([a-z0-9-]+?)(?:--[a-z-]+)?\)/) }.flatten
  end
end
