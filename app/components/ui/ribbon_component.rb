# frozen_string_literal: true

module Ui
  # A short label on a slanted band behind a small mark: a ticket's name or a session's room and time on
  # its card, a section's title. The primary one is the year's dark colour and the secondary one its
  # bright colour, for what is current. A primary one inside a part marked
  # `aria-current="time"` turns to the secondary, as a session does while it runs. Its parent hangs it off
  # an edge.
  class RibbonComponent < ViewComponent::Base
    include LooksHelper

    def initialize(size: :sm, tone: :primary, tag: :span, **html)
      super()
      @axes = { size:, tone: }
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: look(:ribbon, **@axes, class: @html[:class]))
    end
  end
end
