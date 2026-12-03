# frozen_string_literal: true

require "test_helper"

module Ui
  class SidebarComponentTest < ViewComponent::TestCase
    test "opens a group that holds the current page" do
      with_request_url "/admin/news" do
        render_inline(SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o")) do |group|
          group.with_item(href: "/admin/news", icon: "list") { "List" }
        end
      end

      assert_selector "div[data-open] button[aria-expanded=true][aria-controls=news-submenu]"
      assert_selector "#news-submenu a[aria-current=page]", text: "List"
    end

    test "keeps a group closed elsewhere" do
      with_request_url "/admin/rooms" do
        render_inline(SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o")) do |group|
          group.with_item(href: "/admin/news", icon: "list") { "List" }
        end
      end

      assert_selector "button[aria-expanded=false]"
      assert_no_selector "[data-open]"
    end

    test "labels a section" do
      render_inline(SidebarSectionComponent.new(label: "General")) { "items" }

      assert_selector "div.uppercase", text: "General"
    end

    test "frames the header, navigation and footer" do
      render_inline(SidebarComponent.new) do |sidebar|
        sidebar.with_header { "Site" }
        sidebar.with_footer { "Version" }
        "Nav"
      end

      assert_selector "aside.border-r > div.border-b", text: "Site"
      assert_selector "aside > div.border-t", text: "Version"
      assert_text "Nav"
    end

    test "shows an item without a link as information" do
      render_inline(SidebarItemComponent.new(icon: "info-circle")) { "Version dev" }

      assert_no_selector "a"
      assert_selector "div.text-muted-foreground i.fa-info-circle[aria-hidden=true] + span", text: "Version dev"
    end
  end
end
