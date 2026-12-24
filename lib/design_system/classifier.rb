# frozen_string_literal: true

module DesignSystem
  # Sorts a class into what may write it. Layout (arrangement without a value: display, position,
  # flex and grid, sizing keywords, text flow, interactivity, accessibility) may be written anywhere. A look
  # (a token utility, a look keyword, a vendor class) may be written only in the registry. Anything
  # else, a raw scale step or an arbitrary value, belongs nowhere outside the stylesheet's tokens.
  class Classifier
    VARIANTS = /\A(?:[^:\s(]+:)*/

    def initialize(layout:, keywords:, vendor:, tokens:)
      @layout = layout.map { Regexp.new("\\A(?:#{it})\\z") }
      @keywords = keywords.to_set
      @vendor = vendor.map { Regexp.new("\\A(?:#{it})\\z") }
      @tokens = tokens
    end

    def kind(name)
      bare = self.class.bare(name)
      return :layout if layout_bare?(bare)
      return :token if @tokens.utility?(bare.delete_prefix("-"))
      return :keyword if @keywords.include?(bare)
      return :vendor if @vendor.any? { it.match?(bare) }

      :raw
    end

    # A layout class a token also writes, as `--spacing-block` makes `inline-block` an inline size.
    def collides?(name)
      bare = self.class.bare(name)
      layout_bare?(bare) && @tokens.utility?(bare.delete_prefix("-"))
    end

    def layout?(name) = kind(name) == :layout
    def look?(name) = kind(name) != :raw

    def self.bare(name) = name.sub(VARIANTS, "").delete_prefix("!").delete_suffix("!")

    private

    def layout_bare?(bare) = @layout.any? { it.match?(bare) }
  end
end
