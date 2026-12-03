# frozen_string_literal: true

require "test_helper"

module Ui
  class FormBodyComponentTest < ViewComponent::TestCase
    test "spaces the fields with one gap" do
      render_inline(FormBodyComponent.new) { "Fields" }

      assert_selector "div.grid.gap-y-4", text: "Fields"
    end

    test "changes only the columns between column counts" do
      classes = FormBodyComponent::COLUMNS.to_h do |columns, own|
        render_inline(FormBodyComponent.new(columns:)) { "Fields" }
        [ columns, page.find("div")[:class].split - own.to_s.split ]
      end

      assert_equal [ FormBodyComponent::BASE.split ], classes.values.uniq
    end
  end
end
