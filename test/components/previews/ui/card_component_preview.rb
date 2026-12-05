# frozen_string_literal: true

module Ui
  # @display theme admin
  # A framed panel: the raised card holds an admin form or list, the outline cards frame a front-site record.
  # The variant sets the edge and surface; each variant brings its own shape and padding.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/components/game_component.html.erb, app/components/partner_item_component.html.erb,
  #   app/components/speaker_list_item_component.html.erb, app/views/admin/agendas/show.html.erb, and 54 more
  class CardComponentPreview < ViewComponent::Preview
    # A raised card under a title and its description, as an admin index page shows it. The sign-in
    # page pads its card more widely.
    # @param padding select {{ Ui::CardComponent::PADDINGS.keys - [:none] }}
    def default(padding: :md)
      render(Ui::CardComponent.new(title: "議程", description: "管理所有議程", padding: padding.to_sym)) { "Content" }
    end

    # A title without a description, as an edit form shows it.
    def title_only
      render(Ui::CardComponent.new(title: "Edit Room")) { "Content" }
    end

    # No title, so the content starts at the top of the padding.
    def without_title
      render(Ui::CardComponent.new) { "Content" }
    end

    # An outline frame without padding of its own, as a front-site record card uses it: a sponsor pads it,
    # a speaker's card frames its avatar and name.
    # @display theme front
    # @param variant select {{ Ui::CardComponent::VARIANTS.keys - [:raised] }}
    # @param shape select {{ Ui::CardComponent::SHAPES.keys }}
    def outline(variant: :outline, shape: :sm)
      render(Ui::CardComponent.new(variant: variant.to_sym, shape: shape.to_sym, tag: :article, class: "p-6")) { "Record content" }
    end

    # A word longer than the card breaks inside the frame instead of running past it.
    def long_word
      render(Ui::CardComponent.new(title: "Sponsor")) { "https://example.com/#{"a" * 160}" }
    end
  end
end
