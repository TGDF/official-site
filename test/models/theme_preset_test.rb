# frozen_string_literal: true

require "test_helper"

class ThemePresetTest < ActiveSupport::TestCase
  test "the default preset is the front theme in theme.css" do
    front = Rails.root.join("app/assets/stylesheets/theme.css").read[/\[data-theme="front"\] \{(.*?)\n\}/m, 1]

    assert_equal ThemePreset.find(ThemePreset::DEFAULT).colors, front.scan(/--theme-([a-z-]+): ([^;]+);/).to_h { |slot, color| [ slot.underscore.to_sym, color ] }
  end

  test "every preset sets each theme colour a site accepts" do
    ThemePreset.all.each do |preset|
      site = Site.new(preset.options).tap(&:validate)

      assert_equal Site::THEME_COLORS.sort, preset.options.keys.sort, preset.name
      assert_empty site.errors.attribute_names & Site::THEME_COLORS, preset.name
    end
  end
end
