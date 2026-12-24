# frozen_string_literal: true

module Ui
  # A card outlined on the primary strip: a title, its body, and an action at the foot when there is one.
  # The Surface atom draws the strong outline, which the strip's tone scope colours in its foreground; the
  # card spaces its title, each top-level block of its body, and the action with one gap, and fills
  # the height its row gives it so the actions of a row line up. Centred cards centre everything;
  # the others centre only the title and the action.
  class OutlineCardComponent < ViewComponent::Base
    include LooksHelper

    renders_one :action

    def initialize(title:, level:, centered: true, **html)
      super()
      @title = title
      @level = level
      @centered = centered
      @html = html
    end

    private

    # A card that centres only its parts centres its title on its own.
    def title_axes = @centered ? {} : { align: :center }
  end
end
