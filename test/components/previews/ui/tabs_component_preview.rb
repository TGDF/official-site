# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  #
  # Route tabs on ui-sdk Tabs: each tab links to the same page with another view in the panel below. Each is a Tab, which only shows here.
  # The agenda editor switches days with them, and an edit page the locale of its record.
  #
  # - Level: Molecule
  # - Kind: Navigation
  # - Used in: app/views/admin/agendas/show.html.erb
  class TabsComponentPreview < ViewComponent::Preview
    # Three days, one selected.
    # @param selected select { choices: [1, 2, 3] }
    # @param panel text
    def default(selected: 2, panel: "這一天的議程")
      render_with_template(locals: { selected: selected.to_i, panel: })
    end

    # Tabs without a panel, heading a view the page renders itself: the locale a record is edited in.
    def without_panel
      render(Ui::TabsComponent.new(label: "內容語言")) do |tabs|
        tabs.with_tab(href: "?locale=zh-TW", selected: true) { "ZH-TW" }
        tabs.with_tab(href: "?locale=en") { "EN" }
      end
    end
  end
end
