# frozen_string_literal: true

require "test_helper"

module Ui
  class BadgeComponentTest < ViewComponent::TestCase
    test "labels with the variant's colours" do
      render_inline(BadgeComponent.new(variant: :info)) { "zh-TW" }

      assert_selector "span.bg-info.text-info-foreground", text: "zh-TW"
    end

    test "every variant shares its shape and flows in the text" do
      BadgeComponent::VARIANTS.each_key do |variant|
        render_inline(BadgeComponent.new(variant:)) { "Tag" }

        assert_selector "span.inline.rounded.px-1.text-sm"
      end
    end
  end
end
