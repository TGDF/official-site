# frozen_string_literal: true

module Ui
  # The admin's navigation: a header, the navigation as content, and a footer, on a flat Card ruled
  # off from the page by a vertical Separator. It is the panel of a ui-sdk Collapsible. Below lg it
  # opens over the page, under the top bar, from a toggle Button there; from lg it stays beside the
  # page, which the sidebar controller keeps open. `open` renders it opened below lg, as the
  # toggle shows it.
  class SidebarComponent < ViewComponent::Base
    renders_one :header
    renders_one :footer

    def initialize(open: false)
      super()
      @open = open
    end
  end
end
