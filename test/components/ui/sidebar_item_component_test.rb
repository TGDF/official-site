# frozen_string_literal: true

require "test_helper"

module Ui
  class SidebarItemComponentTest < ViewComponent::TestCase
    test "renders a small NavItem with its icon, outside a list" do
      render_inline(SidebarItemComponent.new(href: "/admin", icon: "tachometer", current: true)) { "總覽" }

      assert_selector "a[href='/admin'][aria-current=page].h-8 > i.fa-tachometer + span", text: "總覽"
      assert_no_selector "li"
    end

    test "renders a line of information without a link" do
      render_inline(SidebarItemComponent.new(icon: "info-circle")) { "Version dev" }

      assert_selector "div > i.fa-info-circle + span", text: "Version dev"
      assert_no_link
    end
  end
end
