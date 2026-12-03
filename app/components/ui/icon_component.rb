# frozen_string_literal: true

module Ui
  # A Font Awesome 4 icon, hidden from assistive technology; the text beside it names it.
  # A size sets a square box and draws the glyph at the box's height, centred in it; `none`
  # leaves the glyph at the surrounding font size. Font Awesome's own stylesheet sets the
  # glyph's font outside Tailwind's layers, so the size takes it back with `!`.
  class IconComponent < ViewComponent::Base
    SIZES = {
      sm: "inline-block h-4 w-4 text-center text-base! leading-4!",
      md: "inline-block h-5 w-5 text-center text-xl! leading-5!",
      none: nil
    }.freeze
    TONES = {
      inherit: nil,
      subtle: "text-subtle-foreground",
      destructive: "text-destructive",
      success: "text-success",
      warning: "text-warning",
      info: "text-info"
    }.freeze

    def initialize(name:, size: :sm, tone: :inherit, **html)
      super()
      @name = name
      @size = size
      @tone = tone
      @html = html
    end

    def call
      tag.i(class: class_names("fa", "fa-#{@name}", SIZES.fetch(@size), TONES.fetch(@tone), @html[:class]), aria: { hidden: true })
    end
  end
end
