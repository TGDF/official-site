# frozen_string_literal: true

require "test_helper"

module Ui
  class TableCellComponentTest < ViewComponent::TestCase
    test "draws the value at its weight and tone" do
      [ {}, { weight: :strong }, { tone: :muted } ].each do |axes|
        render_inline(TableCellComponent.new(**axes)) { "1" }

        assert_equal look(:table_cell, **axes), classes(page.find("td"))
      end
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
