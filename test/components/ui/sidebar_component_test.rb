# frozen_string_literal: true

require "test_helper"

module Ui
  class SidebarComponentTest < ViewComponent::TestCase
    test "labels a section" do
      render_inline(SidebarSectionComponent.new(label: "General")) { "items" }

      assert_selector "div.uppercase", text: "General"
    end

    test "frames the header, navigation and footer behind a toggle" do
      render_inline(SidebarComponent.new) do |sidebar|
        sidebar.with_header { "Site" }
        sidebar.with_footer { "Version" }
        "Nav"
      end

      assert_selector "button[aria-label='選單'][aria-expanded=false][aria-controls=admin-sidebar] + aside#admin-sidebar"
      assert_selector "aside > div.border-b", text: "Site"
      assert_selector "aside > nav[aria-label='側邊選單']", text: "Nav"
      assert_selector "aside > div.border-t", text: "Version"
    end

    test "leaves out the header and footer it is not given" do
      render_inline(SidebarComponent.new) { "Nav" }

      assert_no_selector "aside > div"
    end

    test "renders opened below lg when open" do
      render_inline(SidebarComponent.new(open: true)) { "Nav" }

      assert_selector "button[data-open][aria-expanded=true] + aside#admin-sidebar"
    end

    test "shows an item without a link as information" do
      render_inline(SidebarItemComponent.new(icon: "info-circle")) { "Version dev" }

      assert_no_selector "a"
      assert_selector "div.text-muted-foreground i.fa-info-circle[aria-hidden=true] + span", text: "Version dev"
    end
  end
end
