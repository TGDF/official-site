# frozen_string_literal: true

module Ui
  # A card outlined on the primary band: a title, its body, and an action at the foot when there is one.
  # The Card atom draws the frame in the band's foreground; the card spaces its title, each top-level
  # block of its body, and the action with one gap, and fills the height its row gives it so the
  # actions of a row line up. Centred cards centre everything; the others centre only the title and
  # the action.
  class OutlineCardComponent < ViewComponent::Base
    BODY = "flex h-full flex-col gap-6 p-8"
    # What a centred card centres: the whole card, or only its title and action.
    CENTERED = {
      true => { root: "text-center", part: nil },
      false => { root: nil, part: "text-center" }
    }.freeze

    renders_one :action

    def initialize(title:, level:, centered: true, **html)
      super()
      @title = title
      @level = level
      @centered = centered
      @html = html
    end

    private

    def body_class
      class_names(BODY, CENTERED.fetch(@centered)[:root])
    end

    def part_class
      CENTERED.fetch(@centered)[:part]
    end
  end
end
