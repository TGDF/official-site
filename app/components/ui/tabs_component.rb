# frozen_string_literal: true

module Ui
  # Route tabs: the ui-sdk Tabs with each tab a link to another view of the same page, drawn by the
  # Tab atom above a rule. Only the selected tab's view is rendered, in the one panel below; without
  # content the tabs head a view the page renders itself, such as the locale a record is edited in.
  # The arrow keys follow a tab's link as they select it, and the tabs controller puts focus back on
  # the tabs in the page that arrives.
  class TabsComponent < ViewComponent::Base
    include LooksHelper

    renders_many :tabs, lambda { |href:, selected: false, &block|
      @value = href if selected
      tag.ui_tabs_tab(value: href) { render(Ui::TabComponent.new(href:, selected:), &block) }
    }

    def initialize(label:)
      super()
      @label = label
    end
  end
end
