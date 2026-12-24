# frozen_string_literal: true

require "test_helper"

module Ui
  class SidebarGroupComponentTest < ViewComponent::TestCase
    test "opens a group that holds the current page" do
      render_inline(SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o",
                                              current_page: ->(path) { path == "/admin/news" })) do |group|
        group.with_item(href: "/admin/news", icon: "list") { "List" }
        group.with_item(href: "/admin/news/new", icon: "plus") { "New" }
      end

      assert_selector "ui-collapsible[default-open][data-open] > ui-collapsible-trigger > button[aria-expanded=true][aria-controls=news-submenu]"
      assert_selector "ui-collapsible-panel#news-submenu a[aria-current=page]", text: "List"
      assert_selector "#news-submenu a:not([aria-current])", text: "New"
      assert_empty DesignSystem.registry.look(:nav_item, content: :icon).split - page.find("button")[:class].split
    end

    test "marks the item a caller names current" do
      render_inline(SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o")) do |group|
        group.with_item(href: "#", icon: "list", current: true) { "List" }
      end

      assert_selector "[data-open] > #news-submenu a[aria-current=page]", text: "List"
    end

    test "keeps a group closed when none of its items is current" do
      render_inline(SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o")) do |group|
        group.with_item(href: "/admin/news", icon: "list") { "List" }
      end

      assert_selector "ui-collapsible:not([default-open]) button[aria-expanded=false]"
      assert_no_selector "[data-open]"
    end
  end
end
