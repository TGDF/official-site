# frozen_string_literal: true

require "test_helper"

class ThemePresetTest < ActiveSupport::TestCase
  test "the default preset is the front theme in theme.css, fitted to sRGB" do
    front = Rails.root.join("app/assets/stylesheets/theme.css").read[/\[data-theme="front"\] \{(.*?)\n\}/m, 1]
    palette = Rails.root.join("node_modules/tailwindcss/theme.css").read
    colors = ThemePreset.find(ThemePreset::DEFAULT).colors.to_h do |slot, _|
      reference = front[/--theme-#{slot.to_s.dasherize}: var\(--color-([a-z0-9-]+)\);/, 1]
      [ slot, palette[/--color-#{reference}: ([^;]+);/, 1] ]
    end

    assert_equal ThemePreset.find(ThemePreset::DEFAULT).colors, colors.transform_values { fit_to_srgb(it) }
  end

  test "every preset sets each theme colour a site accepts" do
    ThemePreset.all.each do |preset|
      site = Site.new(preset.options).tap(&:validate)

      assert_equal Site::THEME_COLORS.sort, preset.options.keys.sort, preset.name
      assert_empty site.errors.attribute_names & Site::THEME_COLORS, preset.name
    end
  end

  private

  # The hex a browser shows for a CSS colour on an sRGB screen, by the colour library the admin uses.
  def fit_to_srgb(color)
    script = 'import { formatColor, parseColor, toGamut } from "@ui-sdk/core/color"; ' \
             "process.stdout.write(formatColor(toGamut(parseColor(process.argv[1])), 'hex'))"
    IO.popen([ "node", "--input-type=module", "-e", script, color ], chdir: Rails.root, &:read)
  end
end
