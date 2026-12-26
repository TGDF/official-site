# frozen_string_literal: true

module Ui
  # The bar across the top of every admin page, in the year's dark colour, so the year being edited shows
  # on each page: its content spreads from the start, the site switch, to the end, the account. It is
  # an inverse tone scope, as a Strip is. Below lg it leaves room at its start for the Sidebar's toggle.
  class TopbarComponent < ViewComponent::Base
    include LooksHelper

    def initialize(**html)
      super()
      @html = html
    end

    def call
      tag.header(content, **@html.except(:class), data: { tone: "inverse" }, class: look(:topbar, class: @html[:class]))
    end
  end
end
