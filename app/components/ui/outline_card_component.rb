# frozen_string_literal: true

module Ui
  # A card outlined on the primary strip: a title, its body, and an action at the foot when there is one.
  # The Surface atom draws the outline, which the strip's tone scope colours in its foreground; the
  # card spaces its title, each top-level block of its body, and the action with one gap, and fills
  # the height its row gives it so the actions of a row line up. The title and
  # the action are centred; the body aligns itself.
  class OutlineCardComponent < ViewComponent::Base
    include LooksHelper

    renders_one :action

    def initialize(title:, level:, **html)
      super()
      @title = title
      @level = level
      @html = html
    end
  end
end
