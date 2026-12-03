# frozen_string_literal: true

module Ui
  # Help text under a form control.
  class HintComponent < ViewComponent::Base
    SIZES = { sm: "mt-1 text-sm", xs: "text-xs" }.freeze

    def initialize(size: :sm)
      super()
      @size = size
    end

    def call
      tag.p(content, class: "#{SIZES.fetch(@size)} text-muted-foreground")
    end
  end
end
