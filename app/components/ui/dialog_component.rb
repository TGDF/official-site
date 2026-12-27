# frozen_string_literal: true

module Ui
  # A focused task on the ui-sdk Dialog: content under a title, closed by its close button, Escape or a
  # press outside it. Actions on what it holds, such as deleting it, sit beside the close button.
  #
  # At the `center`, over a scrim, it opens as soon as it appears, so a form a turbo-frame loads shows over
  # the page; the dialog controller empties that frame once it closes. In the `corner` it waits for its
  # `trigger`: from lg up it stands beside the page, which stays in use, and below it is a sheet from the
  # foot of the screen that a swipe closes; the dialog breakpoint controller picks between the two. Its content
  # scrolls between its title and its `footer`. With `tabs`, which name its pages, the title is heard only.
  class DialogComponent < ViewComponent::Base
    include LooksHelper

    BESIDE_PAGE = "(min-width: 64rem)"

    renders_one :trigger
    renders_one :tabs
    renders_many :actions
    renders_one :footer

    def initialize(title:, close:, placement: :center, **html)
      super()
      @title = title
      @close = close
      @placement = placement
      @html = html
    end

    private

    def corner? = @placement == :corner

    def attributes
      glue = corner? ? { controller: "dialog-breakpoint", dialog_breakpoint_media_value: BESIDE_PAGE } : { controller: "dialog", action: "openchangecomplete->dialog#discard" }
      { "default-open": (true unless corner?), **@html, data: { **glue, **@html.fetch(:data, {}) } }
    end

    def part(slot) = look(:dialog, slot, placement: @placement, width: corner? ? :md : :lg)
  end
end
