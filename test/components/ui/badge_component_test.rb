# frozen_string_literal: true

require "test_helper"

module Ui
  class BadgeComponentTest < ViewComponent::TestCase
    test "labels with the tone's colours" do
      render_inline(BadgeComponent.new(tone: :info)) { "zh-TW" }

      assert_equal look(:badge, tone: :info), page.find("span", text: "zh-TW")[:class]
      assert_selector "span.bg-info.text-info-foreground"
    end

    test "every tone is as tall in any font at the caption role and never breaks" do
      %i[primary info].each do |tone|
        render_inline(BadgeComponent.new(tone:)) { "Tag" }

        assert_selector "span.inline-flex.h-6.rounded-md.text-body-sm.whitespace-nowrap"
      end
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
