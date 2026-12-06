# frozen_string_literal: true

require "test_helper"

# Translations hold text only: a look in a translated string would escape every check the views
# pass, so a title names its emphasis with a `*_highlight` key instead (docs/design-system.md).
class DesignSystem::TranslationsTest < ActiveSupport::TestCase
  test "no translation carries a class" do
    offenses = Dir[Rails.root.join("config/locales/**/*.yml"), Rails.root.join("app/components/**/*.yml")].flat_map do |file|
      File.foreach(file).with_index(1).filter_map { |line, number| "#{file.delete_prefix("#{Rails.root}/")}:#{number}" if line.include?("class=") }
    end

    assert_empty offenses
  end
end
