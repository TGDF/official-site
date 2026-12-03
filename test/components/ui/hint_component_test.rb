# frozen_string_literal: true

require "test_helper"

module Ui
  class HintComponentTest < ViewComponent::TestCase
    test "mutes the hint with no margin of its own" do
      render_inline(HintComponent.new) { "Leave blank to keep" }

      assert_selector "p.text-sm.text-muted-foreground", text: "Leave blank to keep"
      assert_no_selector "p[class*='mt-']"
    end

    test "changes only the text size between sizes" do
      sm, xs = %i[sm xs].map do |size|
        render_inline(HintComponent.new(size:)) { "Hint" }
        page.find("p")[:class].split
      end

      assert_equal sm - HintComponent::SIZES[:sm].split, xs - HintComponent::SIZES[:xs].split
    end
  end
end
