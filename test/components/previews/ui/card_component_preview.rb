# frozen_string_literal: true

module Ui
  # @display theme admin
  # A framed panel: the raised card holds an admin form or list, the outline cards frame a front-site record.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/components/game_component.html.erb, app/components/partner_item_component.html.erb,
  #   app/components/speaker_list_item_component.html.erb, app/views/admin/rooms/index.html.erb, and 54 more
  class CardComponentPreview < ViewComponent::Preview
    # A raised card under a title and its description, as an admin index page shows it.
    # @param variant select {{ Ui::CardComponent::FRAMES.keys }}
    # @param padding select {{ Ui::CardComponent::PADDINGS.keys }}
    def default(variant: :raised, padding: :md)
      render(Ui::CardComponent.new(title: "Rooms", description: "Manage every room",
                                   variant: variant.to_sym, padding: padding.to_sym)) { "Content" }
    end

    # A title without a description, as an edit form shows it.
    def title_only
      render(Ui::CardComponent.new(title: "Edit Room")) { "Content" }
    end

    # No title, so the content starts at the top of the padding.
    def without_title
      render(Ui::CardComponent.new) { "Content" }
    end

    # An outline frame without padding, as a front-site record card uses it.
    # @display theme front
    def outline
      render(Ui::CardComponent.new(variant: :outline, tag: :article, class: "p-6")) { "Record content" }
    end
  end
end
