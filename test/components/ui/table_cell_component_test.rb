# frozen_string_literal: true

require "test_helper"

module Ui
  class TableCellComponentTest < ViewComponent::TestCase
    test "keeps a value on one line when it must not wrap" do
      render_inline(TableCellComponent.new(wrap: :none)) { "2026-07-16" }

      assert_equal look(:table_cell, wrap: :none), classes(page.find("td", text: "2026-07-16"))
    end

    test "draws the value's prominence" do
      %i[default emphasis muted].each do |variant|
        render_inline(TableCellComponent.new(variant:)) { "1" }

        assert_equal look(:table_cell, variant:), classes(page.find("td"))
      end
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
