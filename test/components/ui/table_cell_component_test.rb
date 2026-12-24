# frozen_string_literal: true

require "test_helper"

module Ui
  class TableCellComponentTest < ViewComponent::TestCase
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
