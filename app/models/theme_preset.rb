# frozen_string_literal: true

# A named set of front theme colours from config/theme_presets.yml, one per theme option.
class ThemePreset
  DEFAULT = :default

  attr_reader :name, :colors

  def self.all
    @all ||= YAML.load_file(Rails.root.join("config/theme_presets.yml")).map { |name, colors| new(name, colors) }
  end

  def self.find(name)
    all.find { it.name == name.to_sym }
  end

  def initialize(name, colors)
    @name = name.to_sym
    @colors = colors.transform_keys(&:to_sym).freeze
  end

  # The colours as site options, such as `{ theme_brand: "oklch(...)" }`.
  def options
    colors.transform_keys { :"theme_#{it}" }
  end
end
