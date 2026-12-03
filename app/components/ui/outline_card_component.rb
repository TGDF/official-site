# frozen_string_literal: true

module Ui
  # A card outlined on the primary band: a title, its body, and an action at the foot when there is one.
  # The card spaces its title, each top-level block of its body, and the action with one gap.
  # Centred cards centre everything; the others centre only the title and the action.
  class OutlineCardComponent < ViewComponent::Base
    renders_one :action

    def initialize(title:, level:, centered: true, **html)
      super()
      @title = title
      @level = level
      @centered = centered
      @html = html
    end
  end
end
