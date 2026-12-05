# frozen_string_literal: true

require "test_helper"

module Ui
  class MenuComponentTest < ViewComponent::TestCase
    test "opens its items from a button named by its label" do
      render_menu(label: "Account")

      assert_selector "ui-menu:not([default-open]) > ui-menu-trigger > button[aria-label=Account]", text: "Me"
      assert_selector "ui-menu > ui-menu-content ui-menu-item[as-child] > a[href='/profile']", text: "Profile", visible: :all
    end

    test "renders open when asked" do
      render_menu(open: true)

      assert_selector "ui-menu[default-open]"
    end

    test "draws its panel as a floating card lined up with the trigger's edge" do
      render_menu(align: :start)

      assert_selector "ui-menu-content.bg-popover.shadow-floating[align=start][side-offset='8']", visible: :all
    end

    test "labels its items with the header" do
      render_inline(MenuComponent.new) do |menu|
        menu.with_trigger { "Me" }
        menu.with_header { "admin@example.com" }
        menu.with_footer_item(href: "/sign_out") { "Sign out" }
      end

      assert_selector "ui-menu-group > ui-menu-group-label .text-caption", text: "admin@example.com", visible: :all
    end

    test "separates footer items only from the items above them" do
      render_inline(MenuComponent.new) do |menu|
        menu.with_trigger { "Me" }
        menu.with_footer_item(href: "/sign_out") { "Sign out" }
      end

      assert_no_selector "hr", visible: :all

      render_inline(MenuComponent.new) do |menu|
        menu.with_trigger { "Me" }
        menu.with_item(href: "/profile") { "Profile" }
        menu.with_footer_item(href: "/sign_out") { "Sign out" }
      end

      assert_selector "ui-menu-item + hr + ui-menu-item a", text: "Sign out", visible: :all
    end

    test "fills its frame only when full" do
      render_menu(width: :fit)

      assert_selector "ui-menu.inline-block > ui-menu-trigger > button:not(.w-full)"

      render_menu(width: :full)

      assert_selector "ui-menu.w-full > ui-menu-trigger > button.w-full"
    end

    test "keeps the old names for callers not yet moved" do
      render_inline(DropdownMenuComponent.new) { |menu| menu.with_trigger { "Me" } }

      assert_selector "ui-menu > ui-menu-trigger > button", text: "Me"

      render_inline(MenuHeaderComponent.new) { "admin@example.com" }

      assert_equal "admin@example.com", page.native.text.strip
    end

    private

    def render_menu(**options)
      render_inline(MenuComponent.new(**options)) do |menu|
        menu.with_trigger { "Me" }
        menu.with_item(href: "/profile") { "Profile" }
      end
    end
  end
end
