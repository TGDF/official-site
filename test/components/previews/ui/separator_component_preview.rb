# frozen_string_literal: true

module Ui
  # @logical_path atoms
  #
  # A rule between two parts of a block, across it or down it, in the border colour, or in the text
  # colour around it (`inherit`), as the rule in a news item and the one on the primary strip.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: `app/components/news_item_component.html.erb`, `app/views/speakers/show.html.erb`,
  #   `app/components/agenda/editor_component.html.erb`
  class SeparatorComponentPreview < ViewComponent::Preview
    # A line between two parts: solid, dashed or a band of hatching, in the border colour or in the text's own.
    # @param variant select {{ DesignSystem.registry.values(:separator, :variant) }}
    # @param tone select {{ DesignSystem.registry.values(:separator, :tone) }}
    # @param orientation select {{ DesignSystem.registry.values(:separator, :orientation) }}
    def default(variant: :solid, tone: :default, orientation: :horizontal)
      render_with_template(locals: { variant: variant.to_sym, tone: tone.to_sym, orientation: orientation.to_sym })
    end

    # A rule under the sessions heading on the primary strip of a speaker's page.
    def on_strip
      render_with_template
    end
  end
end
