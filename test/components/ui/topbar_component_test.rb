# frozen_string_literal: true

require "test_helper"

module Ui
  class TopbarComponentTest < ViewComponent::TestCase
    test "draws its content in the colours of the year's dark bar" do
      render_inline(TopbarComponent.new) { "Menu" }

      assert_equal look(:topbar), classes(page.find("header[data-tone=inverse]", text: "Menu"))
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
