# frozen_string_literal: true

require "test_helper"

module Ui
  class SidebarComponentTest < ViewComponent::TestCase
    test "opens a group that holds the current page" do
      render_inline(SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o",
                                              current_page: ->(path) { path == "/admin/news" })) do |group|
        group.with_item(href: "/admin/news", icon: "list") { "List" }
        group.with_item(href: "/admin/news/new", icon: "plus") { "New" }
      end

      assert_selector "div[data-open] button[aria-expanded=true][aria-controls=news-submenu]"
      assert_selector "#news-submenu a[aria-current=page]", text: "List"
      assert_selector "#news-submenu a:not([aria-current])", text: "New"
    end

    test "marks the item a caller names current" do
      render_inline(SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o")) do |group|
        group.with_item(href: "#", icon: "list", current: true) { "List" }
      end

      assert_selector "div[data-open] #news-submenu a[aria-current=page]", text: "List"
    end

    test "keeps a group closed when none of its items is current" do
      render_inline(SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o")) do |group|
        group.with_item(href: "/admin/news", icon: "list") { "List" }
      end

      assert_selector "button[aria-expanded=false]"
      assert_no_selector "[data-open]"
      assert_no_selector "[aria-current]"
    end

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
