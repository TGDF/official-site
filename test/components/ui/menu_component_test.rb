# frozen_string_literal: true

require "test_helper"

module Ui
  class MenuComponentTest < ViewComponent::TestCase
    test "opens its items from a button named by its label" do
      render_menu(label: "Account")

      assert_selector "ui-menu:not([default-open]) > ui-menu-trigger > button[aria-label=Account]", text: "Me"
      assert_selector "ui-menu > ui-menu-content[hidden] ui-menu-item[as-child] > a[href='/profile']", text: "Profile", visible: :all
    end

    test "shows the label and a caret on its trigger" do
      render_inline(MenuComponent.new) do |menu|
        menu.with_trigger { "TGDF 2026" }
      end

      assert_selector "button > span.truncate:first-child", text: "TGDF 2026"
      assert_selector "button > span.truncate + svg[data-icon=chevron-down].ml-auto"
    end

    test "shows an avatar picture and a caret without a label" do
      render_inline(MenuComponent.new) do |menu|
        menu.with_trigger(avatar: ->(size) { "https://example.com/#{size}.png" })
      end

      assert_selector "button > span > img[src='https://example.com/32.png']"
      assert_selector "button > svg[data-icon=chevron-down]:not(.ml-auto)"
      assert_no_selector "button .truncate"
    end

    test "renders open when asked" do
      render_menu(open: true)

      assert_selector "ui-menu[default-open] > ui-menu-content:not([hidden])"
    end

    test "draws its panel as a floating card in the page's own colours, lined up with the trigger's edge" do
      render_menu(align: :start)

      assert_selector "ui-menu-content.bg-background.shadow-floating[data-tone=default][align=start][side-offset='8']", visible: :all
    end

    test "labels its items with the header" do
      render_inline(MenuComponent.new) do |menu|
        menu.with_trigger { "Me" }
        menu.with_header { "admin@example.com" }
        menu.with_footer_item(href: "/sign_out") { "Sign out" }
      end

      assert_selector "ui-menu-group > ui-menu-group-label .text-body-sm", text: "admin@example.com", visible: :all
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
      render_menu(width: :auto)

      assert_selector "ui-menu.inline-block > ui-menu-trigger > button:not(.w-full)"

      render_menu(width: :full)

      assert_selector "ui-menu.w-full > ui-menu-trigger > button.w-full"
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
