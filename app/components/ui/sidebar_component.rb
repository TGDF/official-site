# frozen_string_literal: true

module Ui
  # The admin sidebar: a header, the navigation as content, and a footer. From lg it stays beside
  # the page; below lg it hides behind a toggle in the top bar and opens over the page under it.
  # `open` renders it opened below lg, as the toggle shows it.
  class SidebarComponent < ViewComponent::Base
    TOGGLE = "peer fixed top-3 left-3 z-20 inline-flex size-10 cursor-pointer items-center justify-center rounded-md " \
             "text-muted-foreground hover:bg-accent hover:text-accent-foreground lg:hidden #{States::FOCUS}".freeze

    renders_one :header
    renders_one :footer

    def initialize(open: false)
      super()
      @open = open
    end
  end
end
