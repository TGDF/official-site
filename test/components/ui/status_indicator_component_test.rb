# frozen_string_literal: true

require "test_helper"

module Ui
  class StatusIndicatorComponentTest < ViewComponent::TestCase
    test "tells a state by its word and by a filled or a hollow square" do
      render_inline(StatusIndicatorComponent.new(tone: :success)) { "Published" }
      assert_selector "span.before\\:bg-success", text: "Published"

      render_inline(StatusIndicatorComponent.new(tone: :muted)) { "Draft" }
      assert_selector "span.before\\:border-thick:not(.before\\:bg-success)", text: "Draft"
    end
  end
end
