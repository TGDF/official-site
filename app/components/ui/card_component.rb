# frozen_string_literal: true

module Ui
  # Every panel: a surface role at an elevation (docs/design-system.md#surfaces). A raised card rests
  # on the page and may hold a title; a floating panel is a menu, a popover or a carried copy; a modal
  # panel is a dialog; a flat card is the sidebar; a muted one is a tab or segment track, or an
  # agenda slot. An outline frames a record (a strong one a part on the primary band), a dashed
  # frame a place that gathers items, and a filled card sets a part apart by its surface alone; a
  # highlight lifts a mark, such as a date, off an image. A scrim is the shade a dialog lays over the
  # page behind it. A place with nothing in it yet is `data-empty`, drawn as a dashed frame.
  # `interactions:` names what the person may do with the card (select, drag, reorder, resize, drop
  # onto), each drawn by its state.
  #
  # The look is the registry's `card`; the shape and padding default by variant there.
  # The frame never clips: content wider than the card breaks its words or scrolls inside its own part, such as a table.
  class CardComponent < ViewComponent::Base
    include LooksHelper

    def initialize(title: nil, description: nil, variant: :raised, shape: nil, padding: nil, interactions: [], tag: :div, **html)
      super()
      @title = title
      @description = description
      @axes = { variant:, shape:, padding:, interactions: Array(interactions).presence }.compact
      @tag = tag
      @html = html
    end

    def frame_class
      look(:card, **@axes, class: @html[:class])
    end
  end
end
