# frozen_string_literal: true

require "test_helper"

module Templates
  class WorkspaceComponentTest < ViewComponent::TestCase
    test "titles the page with its h1 and puts the toolbar above the work area on a surface" do
      render_inline(WorkspaceComponent.new(title: "議程編輯")) do |page|
        page.with_toolbar(label: "日期") { |toolbar| toolbar.with_item_link(href: "/days/new") { "新增日期" } }
        "Work area"
      end

      assert_selector "h1", text: "議程編輯"
      assert_selector ".border-border.bg-background ui-toolbar[aria-label='日期']"
      assert_selector ".border-border.bg-background", text: "Work area"
    end

    test "shows the empty state in place of the work area" do
      render_inline(WorkspaceComponent.new(title: "議程編輯")) do |page|
        page.with_empty_state { "還沒有日期" }
        "Work area"
      end

      assert_selector "[data-empty]", text: "還沒有日期"
      assert_no_text "Work area"
    end
  end
end
