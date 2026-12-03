# frozen_string_literal: true

module Ui
  # A framed panel. The raised card holds an admin form or list under an optional title;
  # the outline cards frame a front-site record such as a game or a speaker.
  class CardComponent < ViewComponent::Base
    FRAMES = {
      raised: "overflow-hidden rounded-md border border-border bg-card shadow-xs",
      outline: "rounded border border-border",
      outline_subtle: "rounded border border-border-subtle"
    }.freeze
    PADDINGS = { none: nil, md: "p-6", lg: "p-8" }.freeze

    def initialize(title: nil, description: nil, variant: :raised, padding: nil, tag: :div, **html)
      super()
      @title = title
      @description = description
      @variant = variant
      @padding = padding || (variant == :raised ? :md : :none)
      @tag = tag
      @html = html
    end

    def frame_class
      class_names(FRAMES.fetch(@variant), @html[:class])
    end

    def padding_class
      PADDINGS.fetch(@padding)
    end
  end
end
