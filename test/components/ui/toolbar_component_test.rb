# frozen_string_literal: true

require "test_helper"

module Ui
  class ToolbarComponentTest < ViewComponent::TestCase
    test "gives its buttons and links one named toolbar" do
      render_inline(ToolbarComponent.new(label: "議程")) do |toolbar|
        toolbar.with_item_link(href: "/days/new", icon: "plus", variant: :outline, size: :sm) { "新增日期" }
        toolbar.with_item_button(variant: :outline, size: :sm) { "重新整理" }
      end

      assert_selector "ui-toolbar[aria-label='議程'] > ui-toolbar-link > a[href='/days/new']", text: "新增日期"
      assert_selector "ui-toolbar > ui-toolbar-link + ui-toolbar-button > button[type=button]", text: "重新整理"
    end
  end
end
