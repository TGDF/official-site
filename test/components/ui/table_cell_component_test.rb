# frozen_string_literal: true

require "test_helper"

module Ui
  class TableCellComponentTest < ViewComponent::TestCase
    test "keeps a value on one line when it must not wrap" do
      render_inline(TableCellComponent.new(wrap: :none)) { "2026-07-16" }

      assert_selector "td.whitespace-nowrap", text: "2026-07-16"
    end

    test "changes only the wrapping with the wrap" do
      normal = cell_classes(wrap: :normal)
      none = cell_classes(wrap: :none)

      assert_equal normal, none - TableCellComponent::WRAPS[:none].split
    end

    private

    def cell_classes(**)
      render_inline(TableCellComponent.new(**)) { "value" }.at_css("td")[:class].split
    end
  end
end
