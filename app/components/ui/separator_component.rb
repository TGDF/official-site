# frozen_string_literal: true

module Ui
  # A horizontal rule between two parts of a block.
  class SeparatorComponent < ViewComponent::Base
    def initialize(**html)
      super()
      @html = html
    end

    def call
      tag.hr(**@html)
    end
  end
end
