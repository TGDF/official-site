# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # A rule between two parts of a block, across it or down it, in the border colour, or in the
  # band's foreground colour on the primary band.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: `app/components/news_list_item_component.html.erb`, `app/views/speakers/show.html.erb`,
  #   `app/components/agenda/editor_component.html.erb`
  class SeparatorComponentPreview < ViewComponent::Preview
    # A rule between a news item's title and excerpt; the item's gap spaces it.
    def default
      render(Ui::SeparatorComponent.new)
    end

    # A rule under the sessions heading on the primary band of a speaker's page.
    def on_band
      render_with_template
    end

    # The lines of the agenda editor's grid: solid on the hour, dashed between, and down each room.
    # @display theme admin
    # @param variant select {{ Ui::SeparatorComponent::VARIANTS.keys }}
    # @param orientation select {{ Ui::SeparatorComponent::ORIENTATIONS.keys }}
    def grid_line(variant: :solid, orientation: :horizontal)
      render(Ui::SeparatorComponent.new(variant: variant.to_sym, orientation: orientation.to_sym, class: "h-16 w-16"))
    end
  end
end
