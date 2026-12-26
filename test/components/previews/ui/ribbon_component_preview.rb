# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A short label on a slanted band behind a small mark, in the year's dark colour or its bright one.
  # It stays on one line; its parent hangs it off the edge of a card.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: the redesign's cards, section titles and navigation
  class RibbonComponentPreview < ViewComponent::Preview
    # A label at each size and tone.
    # @param size select {{ DesignSystem.registry.values(:ribbon, :size) }}
    # @param tone select {{ DesignSystem.registry.values(:ribbon, :tone) }}
    # @param text text
    def default(size: :sm, tone: :primary, text: "101A 13:30–14:30")
      render(Ui::RibbonComponent.new(size: size.to_sym, tone: tone.to_sym)) { text }
    end

    # The bright one on the brand strip, as the current page in a navigation: its mark turns white.
    def on_strip
      render(Ui::StripComponent.new(size: :sm)) { render(Ui::RibbonComponent.new(size: :md, tone: :secondary)) { "講者" } }
    end
  end
end
