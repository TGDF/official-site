# frozen_string_literal: true

module Ui
  # A text link in the primary colour.
  #
  # - Level: Element
  # - Kind: Text
  # - Used in: `app/components/partner_item_component.html.erb`, `app/views/admin/agendas/_agenda.html.erb`, `app/views/admin/indie_space/games/_game.html.erb`, `app/views/admin/menu_items/_menu_item.html.erb`, and 5 more
  class LinkComponentPreview < ViewComponent::Preview
    # A link underlined on hover, the component's default.
    # @param variant select {{ Ui::LinkComponent::VARIANTS.keys }}
    # @param text text
    def default(variant: :underline, text: "Read more")
      render(Ui::LinkComponent.new(href: "#", variant: variant.to_sym)) { text }
    end
  end
end
