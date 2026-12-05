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

    test "draws its header cells and rows from the registry" do
      render_inline(TableComponent.new) do |table|
        table.with_column { "Name" }
      end

      assert_equal look(:table_header_cell), classes(page.find("th", text: "Name"))
      assert_equal look(:table_row), classes(page.find("thead tr"))
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
