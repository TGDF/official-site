# frozen_string_literal: true

module Ui
  # The bare ground a part sits on: its fill, edge and padding, never what it holds
  # (docs/design-system.md#surfaces). A raised surface rests on the page, an outline frames a record and a
  # muted one fills a slot of the agenda. A place with nothing in it yet is `data-empty`, drawn with a
  # dashed edge. What a person may do with a part belongs to the feature that offers it, as in the
  # registry's `agenda_editor`. What floats over the page, such as a menu or a dialog, is its `overlay`.
  #
  # It never clips: content wider than it breaks its words or scrolls inside its own part, such as a table.
  class SurfaceComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :raised, padding: :none, tag: :div, **html)
      super()
      @axes = { variant:, padding: }
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: look(:surface, **@axes, class: @html[:class]))
    end
  end
end
