# frozen_string_literal: true

require "test_helper"

module Templates
  class ListComponentTest < ViewComponent::TestCase
    test "titles the page with its h1 and puts the table on a surface" do
      render_inline(ListComponent.new(title: "標籤", description: "管理所有標籤")) do |page|
        page.with_action(href: "/new") { "新增標籤" }
        page.with_table { |table| table.with_column { "名稱" } }
      end

      assert_selector "h1", text: "標籤"
      assert_no_selector "h2"
      assert_link "新增標籤", href: "/new"
      assert_selector "div.border-border.bg-background table thead th", text: "名稱"
    end

    test "shows the empty state in place of the table" do
      render_inline(ListComponent.new(title: "標籤")) do |page|
        page.with_empty_state { "尚無標籤" }
        page.with_table { |table| table.with_column { "名稱" } }
      end

      assert_selector "[data-empty]", text: "尚無標籤"
      assert_no_selector "table"
    end
  end
end
