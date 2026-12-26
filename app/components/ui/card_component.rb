# frozen_string_literal: true

module Ui
  # A card on a plate shifted behind it: its title on a Ribbon hanging off the corner, its body, which
  # aligns itself, and an action at the foot under a hatched rule, such as a ticket's. Its parent leaves
  # room for the ribbon and the plate.
  class CardComponent < ViewComponent::Base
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
