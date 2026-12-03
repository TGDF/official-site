# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # A horizontal rule between two parts of a block.
  #
  # - Level: Element
  # - Kind: Media
  # - Used in: `app/components/news_list_item_component.html.erb`, `app/views/speakers/show.html.erb`
  class SeparatorComponentPreview < ViewComponent::Preview
    # A rule between a news item's title and excerpt; the item's gap spaces it.
    def default
      render(Ui::SeparatorComponent.new)
    end

    # A rule under the sessions heading on the primary band of a speaker's page.
    def on_band
      render_with_template
    end
  end
end
