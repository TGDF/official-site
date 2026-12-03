# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # A heading on Tailwind's type scale; the caller places it and names its level in the page
  # outline. A visually hidden heading gives a page with no visible title its place in the outline.
  #
  # - Level: Element
  # - Kind: Text
  # - Used in: `app/components/agenda_component.html.erb`, `app/components/game_component.html.erb`, `app/components/news_article_component.html.erb`, `app/components/news_list_item_component.html.erb`, and 9 more
  class HeadingComponentPreview < ViewComponent::Preview
    # A heading at the default size, tone and weight.
    # @param level select [1, 2, 3, 4]
    # @param size select {{ Ui::HeadingComponent::SIZES.keys }}
    # @param tone select {{ Ui::HeadingComponent::TONES.keys }}
    # @param weight select {{ Ui::HeadingComponent::WEIGHTS.keys }}
    # @param visibility select {{ Ui::HeadingComponent::VISIBILITIES.keys }}
    # @param title text
    def default(level: 1, visibility: :visible, size: "3xl", tone: :default, weight: :semibold, title: "Taipei Game Developers Forum")
      render(Ui::HeadingComponent.new(level: level.to_i, size:, tone: tone.to_sym, weight: weight.to_sym,
                                       visibility: visibility.to_sym)) { title }
    end
  end
end
