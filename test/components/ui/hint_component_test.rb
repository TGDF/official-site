# frozen_string_literal: true

require "test_helper"

module Ui
  class HintComponentTest < ViewComponent::TestCase
    test "mutes the hint under a control" do
      render_inline(HintComponent.new) { "Leave blank to keep" }

      assert_selector "p.mt-1.text-sm.text-muted-foreground", text: "Leave blank to keep"
    end

    test "takes the extra small size" do
      render_inline(HintComponent.new(size: :xs)) { "Leave blank to keep" }

      assert_selector "p.text-xs.text-muted-foreground"
    end
  end
end
