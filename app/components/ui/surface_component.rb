# frozen_string_literal: true

module Ui
  # The bare ground a part sits on: its fill, edge, corners and padding, never what it holds
  # (docs/design-system.md#surfaces). A raised surface rests on the page; a floating one is a menu, a
  # popover or a carried copy; a modal one is a dialog and a scrim the shade behind it; a flat one is
  # the sidebar; a muted one is a track or an agenda slot. An outline frames a record (a strong one a
  # part on the primary band), a dashed edge a place that gathers items; a secondary one heads a room
  # and a highlight lifts a mark, such as a date, off an image. A place with nothing in it yet is
  # `data-empty`, drawn with a dashed edge. `interactions:` names what the person may do with it
  # (select, drag, reorder, resize, drop onto), each drawn by its state.
  #
  # The look is the registry's `surface`; the shape and padding default by variant there. It never
  # clips: content wider than it breaks its words or scrolls inside its own part, such as a table.
  class SurfaceComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :raised, shape: nil, padding: nil, interactions: [], tag: :div, **html)
      super()
      @axes = { variant:, shape:, padding:, interactions: Array(interactions).presence }.compact
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: look(:surface, **@axes, class: @html[:class]))
    end
  end
end
