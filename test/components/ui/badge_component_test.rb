# frozen_string_literal: true

require "test_helper"

module Ui
  class BadgeComponentTest < ViewComponent::TestCase
    test "labels with the variant's colours" do
      render_inline(BadgeComponent.new(variant: :info)) { "zh-TW" }

      assert_selector "span.bg-info.text-info-foreground", text: "zh-TW"
    end
  end
end
