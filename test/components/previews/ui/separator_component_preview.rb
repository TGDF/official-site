# frozen_string_literal: true

module Ui
  # @logical_path atoms
  #
  # A rule between two parts of a block, across it or down it, in the border colour, or in the
  # secondary one, as the mark beside a speaker's title.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: `section_header_component`, `card_component`, `sidebar_section_component`, `speaker_item_component`,
  #   `agenda/slot_component`, `agenda/editor_component`
  class SeparatorComponentPreview < ViewComponent::Preview
    # A line between two parts: solid, dashed or a band of hatching, in the border colour or the secondary one.
    # @param variant select {{ DesignSystem.registry.values(:separator, :variant) }}
    # @param tone select {{ DesignSystem.registry.values(:separator, :tone) }}
    # @param orientation select {{ DesignSystem.registry.values(:separator, :orientation) }}
    def default(variant: :solid, tone: :default, orientation: :horizontal)
      render_with_template(locals: { variant: variant.to_sym, tone: tone.to_sym, orientation: orientation.to_sym })
    end
  end
end
