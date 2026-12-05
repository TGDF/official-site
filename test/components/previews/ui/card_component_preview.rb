# frozen_string_literal: true

module Ui
  # @display theme admin
  # Every panel: a surface role at an elevation. A raised card rests on the page and may hold a title;
  # a floating panel is a menu or a popover, a modal one a dialog, a flat one the sidebar and a muted
  # one a track or an agenda slot. Outline and dashed frames edge a record or a place gathering items.
  # A place with nothing in it yet is the `data-empty` state, not a variant.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: admin index and form pages (raised, with a title), sign-in (raised, padding lg),
  #   `agenda/editor_component` (dashed tray, muted rooms, raised or empty slots), `agenda/slot_component` (muted),
  #   `agenda/day_component` (secondary), `game_component`, `partner_item_component`,
  #   `speaker_list_item_component` (outline), `news_thumbnail_component` (inverse)
  class CardComponentPreview < ViewComponent::Preview
    # A raised card under a title and its description, as an admin index page shows it. The sign-in
    # page pads its card more widely.
    # @param padding select {{ Ui::CardComponent::PADDINGS.keys - [:none] }}
    def default(padding: :md)
      render(Ui::CardComponent.new(title: "議程", description: "管理所有議程", padding: padding.to_sym)) { "Content" }
    end

    # Each panel on its own surface and elevation, padded by its content as a menu or a record is.
    # @param variant select {{ Ui::CardComponent::VARIANTS.keys }}
    # @param shape select {{ Ui::CardComponent::SHAPES.keys }}
    def variants(variant: :floating, shape: :surface)
      render(Ui::CardComponent.new(variant: variant.to_sym, shape: shape.to_sym, class: "p-6")) { "Panel content" }
    end

    # An agenda slot with nothing in it yet, drawn from its empty state beside a filled one.
    def empty
      render_with_template
    end

    # An outline frame without padding of its own, as a front-site record card uses it: a sponsor pads it,
    # a speaker's card frames its avatar and name.
    # @display theme front
    # @param variant select {{ Ui::CardComponent::VARIANTS.keys }}
    def front(variant: :outline)
      render(Ui::CardComponent.new(variant: variant.to_sym, tag: :article, class: "p-6")) { "Record content" }
    end

    # A word longer than the card breaks inside the frame instead of running past it.
    def long_word
      render(Ui::CardComponent.new(title: "Sponsor")) { "https://example.com/#{"a" * 160}" }
    end
  end
end
