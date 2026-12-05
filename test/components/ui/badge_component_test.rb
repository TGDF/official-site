# frozen_string_literal: true

require "test_helper"

module Ui
  class BadgeComponentTest < ViewComponent::TestCase
    test "labels with the variant's colours" do
      render_inline(BadgeComponent.new(variant: :info)) { "zh-TW" }

      assert_selector "span.bg-info.text-info-foreground", text: "zh-TW"
    end

    test "every variant is a pill at the label role that flows in the text" do
      BadgeComponent::VARIANTS.each_key do |variant|
        render_inline(BadgeComponent.new(variant:)) { "Tag" }

        assert_selector "span.inline.rounded-full.px-1.text-label"
      end
    end
  end
end
