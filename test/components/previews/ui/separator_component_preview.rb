# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme front
  #
  # A rule between two parts of a block, across it or down it, in the border colour, or in the text
  # colour around it (`inherit`), as the front's rules and the one on the primary strip.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: `app/components/news_item_component.html.erb`, `app/views/speakers/show.html.erb`,
  #   `app/components/agenda/editor_component.html.erb`
  class SeparatorComponentPreview < ViewComponent::Preview
    # A rule between a news item's title and excerpt, in the text colour; the item's gap spaces it.
    def default
      render(Ui::SeparatorComponent.new(variant: :inherit))
    end

    # A rule under the sessions heading on the primary strip of a speaker's page.
    def on_strip
      render_with_template
    end

    # The lines of the agenda editor's grid: solid on the hour, dashed between, and down each room.
    # @display theme admin
    # @param variant select {{ DesignSystem.registry.values(:separator, :variant) }}
    # @param orientation select {{ DesignSystem.registry.values(:separator, :orientation) }}
    def grid_line(variant: :solid, orientation: :horizontal)
      render_with_template(locals: { variant: variant.to_sym, orientation: orientation.to_sym })
    end
  end
end
