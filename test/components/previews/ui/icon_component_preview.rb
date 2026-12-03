# frozen_string_literal: true

module Ui
  # A Font Awesome 4 icon, hidden from assistive technology; the text beside it names it.
  #
  # - Level: Element
  # - Kind: Text
  # - Used in: `app/components/game_component.rb`, `app/components/navigation_component.html.erb`, `app/components/news_side_item_component.html.erb`, `app/components/ui/alert_component.html.erb`, and 5 more
  class IconComponentPreview < ViewComponent::Preview
    # A small icon in the surrounding text colour, the component's default.
    # @param name text
    # @param size select {{ Ui::IconComponent::SIZES.keys }}
    # @param tone select {{ Ui::IconComponent::TONES.keys }}
    def default(name: "edit", size: :sm, tone: :inherit)
      render(Ui::IconComponent.new(name:, size: size.to_sym, tone: tone.to_sym))
    end
  end
end
