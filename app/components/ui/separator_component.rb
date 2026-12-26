# frozen_string_literal: true

module Ui
  # A rule between two parts of a block, across it or down it. A solid rule draws in the border
  # colour; a dashed one is a minor line of a grid; a hatch one
  # fills the space beside a front title and is hidden from screen readers; a secondary one is a bright mark beside a line of text.
  class SeparatorComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :solid, tone: :default, orientation: :horizontal, **html)
      super()
      @variant = variant
      @tone = tone
      @orientation = orientation
      @html = html
    end

    def call
      tag.hr(**@html, class: look(:separator, variant: @variant, tone: @tone, orientation: @orientation, class: @html[:class]).presence,
                      aria: { orientation: (@orientation if @orientation == :vertical), hidden: (true if @variant == :hatch) }.compact.presence)
    end
  end
end
