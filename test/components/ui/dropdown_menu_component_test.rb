# frozen_string_literal: true

require "test_helper"

module Ui
  class DropdownMenuComponentTest < ViewComponent::TestCase
    test "opens its panel from a button that controls it" do
      render_menu(label: "Account")

      panel_id = page.find("div[id^=dropdown]", visible: :all)[:id]

      assert_selector "div[data-controller=dropdown]:not([data-open])"
      assert_selector "button[aria-label=Account][aria-expanded=false][aria-controls='#{panel_id}']"
      assert_selector "##{panel_id} a[href='/profile']", text: "Profile", visible: :all
    end

    test "renders open with the panel shown and the button expanded" do
      render_menu(open: true)

      assert_selector "div[data-controller=dropdown][data-open] > button[aria-expanded=true]"
      assert_selector "a[href='/profile']", text: "Profile"
    end

    test "separates footer items only from the items above them" do
      render_inline(DropdownMenuComponent.new(open: true)) do |menu|
        menu.with_trigger { "Me" }
        menu.with_footer_item(href: "/sign_out") { "Sign out" }
      end

      assert_link "Sign out"
      assert_no_selector ".border-t"

      render_inline(DropdownMenuComponent.new(open: true)) do |menu|
        menu.with_trigger { "Me" }
        menu.with_item(href: "/profile") { "Profile" }
        menu.with_footer_item(href: "/sign_out") { "Sign out" }
      end

      assert_selector ".border-t a", text: "Sign out"
    end

    test "changes only the panel's edge between alignments" do
      start, finish = %i[start end].map { |align| classes_of(align:) }

      assert_equal({ root: [], trigger: [], panel: %w[left-0] }, diff(start, finish))
    end

    test "changes only the root's width between widths" do
      fit, full = %i[fit full].map { |width| classes_of(width:) }

      assert_equal({ root: %w[inline-block], trigger: [], panel: [] }, diff(fit, full))
    end

    test "gives its trigger a keyboard focus ring" do
      render_menu

      assert_selector "button.focus-visible\\:ring-2"
    end

    private

    def render_menu(**options)
      render_inline(DropdownMenuComponent.new(**options)) do |menu|
        menu.with_trigger { "Me" }
        menu.with_item(href: "/profile") { "Profile" }
      end
    end

    def classes_of(**options)
      render_menu(**options)
      {
        root: page.find("div[data-controller=dropdown]", visible: :all)[:class].split,
        trigger: page.find("button", visible: :all)[:class].split,
        panel: page.find("div[id^=dropdown]", visible: :all)[:class].split
      }
    end

    def diff(one, other)
      one.to_h { |part, classes| [ part, classes - other.fetch(part) ] }
    end
  end
end
