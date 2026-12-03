# frozen_string_literal: true

require "test_helper"

module Ui
  class TableComponentTest < ViewComponent::TestCase
    test "puts columns in the header and content in the body" do
      render_inline(TableComponent.new) do |table|
        table.with_column { "Name" }
        render_inline(TableRowComponent.new) { "<td>Main hall</td>".html_safe }
      end

      assert_selector "thead th", text: "Name"
    end

    test "marks a disabled row" do
      render_inline(TableRowComponent.new(disabled: true)) { "" }

      assert_selector "tr[data-disabled]"
    end

    test "renders a muted cell" do
      render_inline(TableCellComponent.new(variant: :muted)) { "2026-07-16" }

      assert_selector "td.text-muted-foreground", text: "2026-07-16"
    end
  end
end
