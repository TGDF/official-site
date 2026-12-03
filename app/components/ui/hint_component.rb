# frozen_string_literal: true

module Ui
  # Help text under a form control; the Field around it sets the gap.
  class HintComponent < ViewComponent::Base
    BASE = "text-muted-foreground"
    SIZES = { sm: "text-sm", xs: "text-xs" }.freeze

    def initialize(size: :sm)
      super()
      @size = size
    end

    def call
      tag.p(content, class: class_names(BASE, SIZES.fetch(@size)))
    end
  end
end
