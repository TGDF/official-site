# frozen_string_literal: true

require "test_helper"

module Ui
  class SidebarComponentTest < ViewComponent::TestCase
    test "labels a section" do
      render_inline(SidebarSectionComponent.new(label: "General")) { "items" }

      assert_equal look(:sidebar, :section_label), classes(page.find("div", text: "General", exact_text: true))
    end

    test "frames the header, navigation and footer behind a toggle" do
      render_inline(SidebarComponent.new) do |sidebar|
        sidebar.with_header { "Site" }
        sidebar.with_footer(icon: "info-circle") { "Version" }
        "Nav"
      end

      assert_selector "ui-collapsible-trigger button[aria-label='選單'][aria-expanded=false][aria-controls=admin-sidebar]"
      assert_equal look(:sidebar, :toggle), classes(page.find("ui-collapsible-trigger"))
      assert_selector "ui-collapsible-panel#admin-sidebar > aside.bg-background + hr[aria-orientation=vertical]"
      assert_selector "aside > div > div + hr", visible: :all
      assert_selector "aside > div", text: "Site"
      assert_selector "aside > nav[aria-label='側邊選單']", text: "Nav"
      assert_selector "aside > hr + div > div.text-caption > i.fa-info-circle + span", text: "Version"
    end

    test "leaves out the header and footer it is not given" do
      render_inline(SidebarComponent.new) { "Nav" }

      assert_no_selector "aside > div"
      assert_no_selector "aside > hr"
    end

    test "renders opened below lg when open" do
      render_inline(SidebarComponent.new(open: true)) { "Nav" }

      assert_selector "ui-collapsible[default-open][data-open] button[aria-expanded=true]"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
