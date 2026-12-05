# frozen_string_literal: true

module Ui
  # Alias for callers not yet moved: links between views of one page are Tabs.
  class SegmentedNavComponent < TabsComponent
    def with_item(href:, current: false, &)
      with_tab(href:, selected: current, &)
    end
  end
end
