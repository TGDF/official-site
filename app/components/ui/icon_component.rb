# frozen_string_literal: true

module Ui
  # A Font Awesome 4 icon, hidden from assistive technology; the text beside it names it.
  class IconComponent < ViewComponent::Base
    SIZES = { sm: "h-4 w-4", md: "h-5 w-5", none: nil }.freeze
    TONES = { inherit: nil, subtle: "text-subtle-foreground" }.freeze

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
