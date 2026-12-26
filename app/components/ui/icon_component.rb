# frozen_string_literal: true

module Ui
  # A Lucide icon (https://lucide.dev/icons) in the text's colour, hidden from assistive technology; the
  # text beside it names it. A size is its square box. A name Lucide does not have raises.
  class IconComponent < ViewComponent::Base
    include LooksHelper

    def initialize(name:, size: :md, tone: :inherit, **html)
      super()
      @name = name
      @axes = { size:, tone: }
      @html = html
    end

    def call
      helpers.lucide_icon(@name, **@html, class: look(:icon, **@axes, class: @html[:class]), data: { icon: @name })
    end
  end
end
