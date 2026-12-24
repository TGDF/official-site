# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A run of text at a size and a tone other than the page's own, such as a muted caption, a
  # form field's label or its hint. Without a size it takes its container's.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/agenda/slot_component.html.erb`, `app/components/agenda/editor_component.html.erb`,
  #   `app/components/footer_component.rb`, `app/components/speaker_item_component.html.erb`, and 7 more
  class TextComponentPreview < ViewComponent::Preview
    # A line of text at each tone, size and weight; without a size it takes the one around it.
    # @param tone select {{ DesignSystem.registry.values(:text, :tone) }}
    # @param size select {{ DesignSystem.registry.values(:text, :size) }}
    # @param weight select {{ DesignSystem.registry.values(:text, :weight) }}
    # @param text text
    def default(tone: :muted, size: :sm, weight: :normal, text: "10:00 - 10:40")
      render(Ui::TextComponent.new(tone: tone.to_sym, size: size.to_sym, weight: weight.to_sym, tag: :p)) { text }
    end
  end
end
