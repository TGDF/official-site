# frozen_string_literal: true

require "test_helper"

module Ui
  class DropdownMenuComponentTest < ViewComponent::TestCase
    test "opens its panel from a button that controls it" do
      render_inline(DropdownMenuComponent.new(label: "Account")) do |menu|
        menu.with_trigger { "Me" }
        menu.with_item(href: "/profile") { "Profile" }
      end

      panel_id = page.find("div[id^=dropdown]", visible: :all)[:id]

      assert_selector "button[aria-label=Account][aria-expanded=false][aria-controls='#{panel_id}']"
      assert_selector "##{panel_id}.in-data-open\\:block a[href='/profile']", text: "Profile", visible: :all
    end

    test "marks the current item" do
      render_inline(MenuItemComponent.new(href: "/sites/1", current: true)) { "2026" }

      assert_selector "a[aria-current=page]", text: "2026"
    end

    test "submits a method item through a form" do
      render_inline(MenuItemComponent.new(href: "/session", method: :delete)) { "Sign out" }

      assert_selector "form[action='/session'] button", text: "Sign out"
    end
  end
end
