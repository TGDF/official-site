# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # Route tabs: each tab links to the same page with another view in the panel below. The agenda
  # editor switches days with them.
  #
  # - Level: Component
  # - Kind: Navigation
  # - Used in: app/views/admin/agendas/show.html.erb
  class TabsComponentPreview < ViewComponent::Preview
    # Three days with the second selected.
    # @param panel text
    def default(panel: "第二天的議程")
      render(Ui::TabsComponent.new(label: "日期")) do |tabs|
        tabs.with_tab(href: "?day=1") { "第一天" }
        tabs.with_tab(href: "?day=2", selected: true) { "第二天" }
        tabs.with_tab(href: "?day=3") { "第三天" }
        panel
      end
    end
  end
end
