# frozen_string_literal: true

module Ui
  # A framed panel. The raised card holds an admin form or list under an optional title, or an item
  # on the agenda; the outline cards frame a front-site record such as a game or a speaker; a dashed
  # card frames a place that gathers items, and an empty card is a place still waiting for one; a filled card sets a part apart by its surface alone.
  #
  # The frame never clips: content wider than the card breaks its words or scrolls inside its own part, such as a table.
  class CardComponent < ViewComponent::Base
    BASE = "break-words"
    VARIANTS = {
      raised: "border border-border bg-card shadow-xs",
      outline: "border border-border",
      outline_subtle: "border border-border-subtle",
      dashed: "border border-dashed border-border",
      empty: "border border-dashed border-input bg-muted",
      muted: "bg-muted",
      secondary: "bg-secondary text-secondary-foreground",
      inverse: "bg-background text-primary"
    }.freeze
    SHAPES = { md: "rounded-md", sm: "rounded", square: nil }.freeze
    PADDINGS = { none: nil, md: "p-6", lg: "p-8" }.freeze
    # The shape and padding each variant takes when the caller names none: an admin panel is padded,
    # a front record and a filled part pad themselves.
    DEFAULTS = {
      raised: { shape: :md, padding: :md },
      outline: { shape: :sm, padding: :none },
      outline_subtle: { shape: :sm, padding: :none },
      dashed: { shape: :md, padding: :none },
      empty: { shape: :md, padding: :none },
      muted: { shape: :square, padding: :none },
      secondary: { shape: :square, padding: :none },
      inverse: { shape: :square, padding: :none }
    }.freeze

    def initialize(title: nil, description: nil, variant: :raised, shape: nil, padding: nil, tag: :div, **html)
      super()
      @title = title
      @description = description
      @variant = variant
      defaults = DEFAULTS.fetch(variant)
      @shape = shape || defaults[:shape]
      @padding = padding || defaults[:padding]
      @tag = tag
      @html = html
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
