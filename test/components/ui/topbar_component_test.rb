# frozen_string_literal: true

require "test_helper"

module Ui
  class TopbarComponentTest < ViewComponent::TestCase
    test "lines its content up at the end of the bar" do
      render_inline(TopbarComponent.new) { "Menu" }

      assert_equal look(:topbar), classes(page.find("header", text: "Menu"))
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
