# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # Every panel: a surface role at an elevation. A raised card rests on the page and may hold a title;
  # a floating panel is a menu or a popover, a modal one a dialog, a flat one the sidebar and a muted
  # one a track or an agenda slot. Outline and dashed frames edge a record or a place gathering items.
  # A place with nothing in it yet is the `data-empty` state, not a variant; what the person may do
  # with a card (select, drag, reorder, resize, drop onto) is its `interactions:`.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: admin index and form pages (raised, with a title), sign-in (raised, padding block),
  #   `agenda/editor_component` (dashed tray, muted rooms, raised or empty slots), `agenda/slot_component` (muted),
  #   `agenda/day_component` (secondary), `game_component`, `partner_item_component`,
  #   `speaker_item_component` (outline), `news_thumbnail_component` (highlight), `outline_card_component` (outline_strong)
  class CardComponentPreview < ViewComponent::Preview
    # A raised card under a title and its description, as an admin index page shows it. The sign-in
    # page pads its card more widely.
    # @param padding select {{ DesignSystem.registry.values(:card, :padding) }}
    # @display theme admin
    def default(padding: :cluster)
      render(Ui::CardComponent.new(title: "議程", description: "管理所有議程", padding: padding.to_sym)) { "Content" }
    end

    # Each panel on its own surface and elevation, padded by its content as a menu or a record is.
    # @param variant select {{ DesignSystem.registry.values(:card, :variant) }}
    # @param shape select {{ DesignSystem.registry.values(:card, :shape) }}
    def variants(variant: :floating, shape: :surface)
      render(Ui::CardComponent.new(variant: variant.to_sym, shape: shape.to_sym, padding: :cluster)) { "Panel content" }
    end

    # An agenda slot with nothing in it yet, drawn from its empty state beside a filled one.
    # @display theme admin
    def empty
      render_with_template
    end

    # An outline frame without padding of its own, as a front-site record card uses it: a sponsor pads it,
    # a speaker's card frames its avatar and name.
    # @display theme front
    # @param variant select {{ DesignSystem.registry.values(:card, :variant) }}
    def front(variant: :outline)
      render(Ui::CardComponent.new(variant: variant.to_sym, tag: :article, padding: :cluster)) { "Record content" }
    end

    # What a person may do with a panel, each drawn by its state: hover, focus or drag it to see one.
    # @display theme admin
    # @param interactions select {{ DesignSystem.registry.values(:card, :interactions) }}
    def interactions(interactions: :selectable)
      render(Ui::CardComponent.new(interactions: interactions.to_sym, tabindex: 0)) { "開幕" }
    end

    # A list of sessions that may be selected, dragged and dropped into, as the agenda editor's tray holds them.
    # @display theme admin
    def interactive
      render(Ui::CardComponent.new(variant: :dashed, padding: :related, interactions: %i[drop_target], data: { active: "" })) do
        render(Ui::CardComponent.new(variant: :raised, padding: :compact, interactions: %i[selectable draggable], tabindex: 0)) { "開幕" }
      end
    end

    # A word longer than the card breaks inside the frame instead of running past it.
    def long_word
      render(Ui::CardComponent.new(title: "Sponsor")) { "https://example.com/#{"a" * 160}" }
    end
  end
end
