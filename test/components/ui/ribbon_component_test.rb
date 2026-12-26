# frozen_string_literal: true

require "test_helper"

module Ui
  class RibbonComponentTest < ViewComponent::TestCase
    test "labels on the band of its size and tone, as the tag its place needs" do
      render_inline(RibbonComponent.new(size: :lg, tone: :secondary, tag: :h2, class: "self-start")) { "Speakers" }

      assert_equal look(:ribbon, size: :lg, tone: :secondary, class: "self-start"), page.find("h2", text: "Speakers")[:class]
    end

    private

    def look(...) = ApplicationController.helpers.look(...)
  end
end
