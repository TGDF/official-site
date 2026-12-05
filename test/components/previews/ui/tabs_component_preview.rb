# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  #
  # Route tabs on ui-sdk Tabs: each tab links to the same page with another view in the panel below.
  # The agenda editor switches days with them, and an edit page the locale of its record.
  #
  # - Level: Molecule
  # - Kind: Navigation
  # - Used in: app/views/admin/agendas/show.html.erb
  class TabsComponentPreview < ViewComponent::Preview
    # Three days with the second selected.
    # @param panel text
    def default(panel: "第二天的議程")
      render_with_template(locals: { panel: })
    end

    # The days in the front theme, as a shared part shows in each theme.
    # @display theme front
    def front
      render_with_template(template: "ui/tabs_component_preview/default", locals: { panel: "第二天的議程" })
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
