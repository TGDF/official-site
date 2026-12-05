# frozen_string_literal: true

require "test_helper"

module Ui
  class HintComponentTest < ViewComponent::TestCase
    test "mutes the hint with no margin of its own" do
      render_inline(HintComponent.new) { "Leave blank to keep" }

      assert_selector "p.text-caption.text-muted-foreground", text: "Leave blank to keep"
      assert_no_selector "p[class*='mt-']"
    end
  end
end
