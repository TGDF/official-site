# frozen_string_literal: true

module Ui
  # A Font Awesome 4 icon, hidden from assistive technology; the text beside it names it.
  # A size sets a square box from the Size foundation and draws the glyph at the box's height,
  # centred in it; `none` leaves the glyph at the surrounding font size. Font Awesome's own
  # stylesheet sets the glyph's font outside Tailwind's layers, so the size takes it back with `!`.
  class IconComponent < ViewComponent::Base
    SIZES = {
      sm: "inline-block size-3.5 glyph-3.5! text-center",
      md: "inline-block size-4 glyph-4! text-center",
      lg: "inline-block size-5 glyph-5! text-center",
      none: nil
    }.freeze
    TONES = {
      inherit: nil,
      muted: "text-muted-foreground",
      destructive: "text-destructive",
      success: "text-success",
      warning: "text-warning",
      info: "text-info"
    }.freeze
    # Alias for callers not yet moved.
    TONE_ALIASES = { subtle: :muted }.freeze

    def initialize(name:, size: :md, tone: :inherit, **html)
      super()
      @name = name
      @size = size
      @tone = TONE_ALIASES.fetch(tone, tone)
      @html = html
    end

    def call
      tag.i(class: class_names("fa", "fa-#{@name}", SIZES.fetch(@size), TONES.fetch(@tone), @html[:class]), aria: { hidden: true })
    end
  end
end
