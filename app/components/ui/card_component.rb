# frozen_string_literal: true

module Ui
  # Every panel: a surface role at an elevation (docs/design-system.md#surfaces). A raised card rests
  # on the page and may hold a title; a floating panel is a menu, a popover or a carried copy; a modal
  # panel is a dialog; a flat card is the sidebar; a muted one is a tab or segment track, or an
  # agenda slot. An outline frames a record, a dashed frame a place that gathers items, and a filled
  # card sets a part apart by its surface alone. On the primary band an outline draws in the band's
  # foreground (outline_inverse), as a rule on it does. A scrim is the shade a dialog lays over the
  # page behind it. A place with nothing in it yet is `data-empty`, drawn by States::EMPTY on any card
  # with an edge.
  #
  # The frame never clips: content wider than the card breaks its words or scrolls inside its own part, such as a table.
  class CardComponent < ViewComponent::Base
    BASE = "break-words #{States::EMPTY}".freeze
    VARIANTS = {
      raised: "border border-border bg-card shadow-raised",
      floating: "border border-border bg-popover text-foreground shadow-floating",
      modal: "border border-border bg-popover text-foreground shadow-modal",
      flat: "bg-card",
      muted: "bg-muted text-foreground",
      outline: "border border-border",
      outline_inverse: "border border-primary-foreground",
      dashed: "border border-dashed border-border",
      secondary: "bg-secondary text-secondary-foreground",
      inverse: "bg-background text-primary",
      scrim: "bg-scrim"
    }.freeze
    # Alias for callers not yet moved.
    VARIANT_ALIASES = { outline_subtle: :outline, empty: :outline }.freeze
    SHAPES = { surface: "rounded-surface", none: "rounded-none" }.freeze
    # Alias for callers not yet moved.
    SHAPE_ALIASES = { md: :surface, sm: :surface, square: :none }.freeze
    PADDINGS = { none: nil, md: "p-6", lg: "p-8" }.freeze
    # The shape and padding each variant takes when the caller names none: a raised card holding a
    # form or a list is padded; a record, a panel and a filled part pad themselves.
    DEFAULTS = {
      raised: { shape: :surface, padding: :md },
      floating: { shape: :surface, padding: :none },
      modal: { shape: :surface, padding: :none },
      flat: { shape: :none, padding: :none },
      muted: { shape: :none, padding: :none },
      outline: { shape: :surface, padding: :none },
      outline_inverse: { shape: :none, padding: :none },
      dashed: { shape: :surface, padding: :none },
      secondary: { shape: :none, padding: :none },
      inverse: { shape: :none, padding: :none },
      scrim: { shape: :none, padding: :none }
    }.freeze

    def initialize(title: nil, description: nil, variant: :raised, shape: nil, padding: nil, tag: :div, **html)
      super()
      @title = title
      @description = description
      @variant = VARIANT_ALIASES.fetch(variant, variant)
      defaults = DEFAULTS.fetch(@variant)
      @shape = shape ? SHAPE_ALIASES.fetch(shape, shape) : defaults[:shape]
      @padding = padding || defaults[:padding]
      @tag = tag
      @html = variant == :empty ? html.merge(data: { **html.fetch(:data, {}), empty: "" }) : html
    end

    def frame_class
      class_names(BASE, VARIANTS.fetch(@variant), SHAPES.fetch(@shape), @html[:class])
    end

    def body_class
      class_names("flex flex-col gap-6", PADDINGS.fetch(@padding))
    end

    # A card without a title or padding gives its content the whole frame.
    def body?
      @title.present? || PADDINGS.fetch(@padding).present?
    end
  end
end
