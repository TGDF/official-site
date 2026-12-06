# frozen_string_literal: true

require "test_helper"
require "open3"

# The build guard: Tailwind given every source the app has, translations included, generates no
# look the registry alone would not, so a look written outside the registry cannot reach the page.
class DesignSystem::BuildTest < ActiveSupport::TestCase
  STYLESHEET = Rails.root.join("app/assets/stylesheets/theme.css")
  TRANSLATIONS = [ "config/locales/**/*.yml", "app/components/**/*.yml" ].freeze
  CLASS = /(?<![\w\\])\.(-?[A-Za-z_\\](?:\\.|[\w-])*)/

  test "every source but the registry adds layout classes only" do
    registry = build(sources.grep(/design_system\.json/))
    everything = build(sources + TRANSLATIONS.map { Rails.root.join(it).to_s })

    classifier = DesignSystem.registry.classifier
    assert_empty (everything - registry).reject { classifier.layout?(it) }
  end

  private

  # The stylesheet's own sources, as absolute paths.
  def sources = STYLESHEET.read.scan(/^@source "([^"]+)";/).flatten.map { File.expand_path(it, STYLESHEET.dirname) }

  # The class names Tailwind generates from the stylesheet's tokens and the given sources.
  def build(paths)
    Dir.mktmpdir("build-guard", Rails.root.join("tmp")) do |dir|
      input = File.join(dir, "theme.css")
      File.write(input, STYLESHEET.read.gsub(/^@source .*\n/, "") + paths.map { %(@source "#{it}";\n) }.join)
      output, status = Open3.capture2e(Rails.root.join("node_modules/.bin/tailwindcss").to_s, "-i", input, "-o", File.join(dir, "out.css"))
      assert status.success?, output

      File.read(File.join(dir, "out.css")).gsub(%r{/\*.*?\*/}m, "").scan(CLASS).flatten.map { it.gsub(/\\(.)/, '\1') }.uniq
    end
  end
end
