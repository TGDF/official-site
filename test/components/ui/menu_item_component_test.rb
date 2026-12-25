# frozen_string_literal: true

require "test_helper"

module Ui
  class MenuItemComponentTest < ViewComponent::TestCase
    test "renders a ui-sdk menu item as its link" do
      render_inline(MenuItemComponent.new(href: "/sites/2")) { "2025" }

      assert_selector "ui-menu-item[as-child] > a[href='/sites/2']:not([aria-current])", text: "2025"
    end

    test "marks the current item and draws it as selected" do
      render_inline(MenuItemComponent.new(href: "/sites/1", current: true)) { "2026" }

      assert_selector "a[aria-current=page].aria-current\\:bg-selected", text: "2026"
    end

    test "draws the item ui-sdk highlights" do
      render_inline(MenuItemComponent.new(href: "/sites/1")) { "2026" }

      assert_selector "a.data-highlighted\\:bg-muted.focus-visible\\:outline-foreground"
      assert_equal DesignSystem.registry.look(:menu_item), page.find("a")[:class]
    end

    test "submits a method item through Turbo" do
      render_inline(MenuItemComponent.new(href: "/session", method: :delete)) { "Sign out" }

      assert_selector "ui-menu-item > a[href='/session'][data-turbo-method=delete]", text: "Sign out"
    end

    test "changes only the text colour and its highlight between tones" do
      default, primary = %i[default primary].map do |tone|
        render_inline(MenuItemComponent.new(href: "/", current: true, tone:)) { "Item" }
        page.find("a")[:class].split
      end

      assert_equal %w[text-foreground data-highlighted:text-foreground], default - primary
      assert_equal %w[text-primary data-highlighted:text-link-hover], primary - default
    end
  end
end
