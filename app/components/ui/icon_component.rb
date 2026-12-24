# frozen_string_literal: true

module Ui
  # A Font Awesome 4 icon, hidden from assistive technology; the text beside it names it.
  # A size sets a square box and draws the glyph at the box's height, centred in it; `inline` leaves
  # the glyph at the surrounding font size.
  class IconComponent < ViewComponent::Base
    include LooksHelper

    def initialize(name:, size: :md, tone: :inherit, **html)
      super()
      @name = name
      @axes = { size:, tone: }
      @html = html
    end

    def call
      tag.i(**@html, class: class_names(look(:icon, **@axes, class: @html[:class]), glyph), aria: { hidden: true })
    end

    private

    # Which glyph to draw is data, not a look.
    def glyph = "fa-#{@name}"
  end
end
