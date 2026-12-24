# frozen_string_literal: true

require "test_helper"

module Ui
  class BadgeComponentTest < ViewComponent::TestCase
    test "labels with the variant's colours" do
      render_inline(BadgeComponent.new(variant: :info)) { "zh-TW" }

      assert_equal look(:badge, variant: :info), page.find("span", text: "zh-TW")[:class]
      assert_selector "span.bg-info.text-info-foreground"
    end

    test "every variant is as tall in any font at the caption role and never breaks" do
      %i[primary info].each do |variant|
        render_inline(BadgeComponent.new(variant:)) { "Tag" }

        assert_selector "span.inline-flex.h-badge.rounded-badge.text-caption.whitespace-nowrap"
      end
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
