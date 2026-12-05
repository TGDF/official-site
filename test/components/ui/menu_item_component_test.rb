# frozen_string_literal: true

require "test_helper"

module Ui
  class MenuItemComponentTest < ViewComponent::TestCase
    test "marks the current item and draws it as selected" do
      render_inline(MenuItemComponent.new(href: "/sites/1", current: true)) { "2026" }

      assert_selector "a[aria-current=page].aria-current\\:bg-selected", text: "2026"
    end

    test "leaves other items unmarked" do
      render_inline(MenuItemComponent.new(href: "/sites/2")) { "2025" }

      assert_selector "a:not([aria-current])", text: "2025"
    end

    test "submits a method item through a form" do
      render_inline(MenuItemComponent.new(href: "/session", method: :delete)) { "Sign out" }

      assert_selector "form[action='/session'] button.focus-visible\\:ring-2", text: "Sign out"
    end

    test "changes only the text colour and its hover between variants" do
      default, link = %i[default link].map do |variant|
        render_inline(MenuItemComponent.new(href: "/", current: true, variant:)) { "Item" }
        page.find("a")[:class].split
      end

      assert_equal %w[text-foreground hover:text-accent-foreground], default - link
      assert_equal %w[text-primary hover:text-primary-hover], link - default
    end
  end
end
