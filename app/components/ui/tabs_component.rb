# frozen_string_literal: true

module Ui
  # Route tabs: each tab is a link to the same page showing another view in the one panel below,
  # so only the selected tab's view is rendered. The tabs controller moves between tabs with the
  # arrow keys, Home and End, following each link as it selects it.
  class TabsComponent < ViewComponent::Base
    TAB = "-mb-px inline-flex items-center border-b-2 border-transparent px-3 py-2 text-sm font-medium whitespace-nowrap " \
          "text-muted-foreground hover:text-foreground aria-selected:border-primary aria-selected:text-foreground #{States::FOCUS}".freeze

    renders_many :tabs, lambda { |href:, selected: false, &block|
      link_to(href, class: TAB, role: "tab", id: (selected_tab_id if selected), tabindex: (selected ? 0 : -1),
                    aria: { selected:, controls: panel_id }, data: { tabs_target: "tab", action: "keydown->tabs#move" }, &block)
    }

    def initialize(label:)
      super()
      @label = label
    end

    private

    def panel_id = "tabs-panel-#{object_id}"

    def selected_tab_id = "tabs-selected-#{object_id}"
  end
end
