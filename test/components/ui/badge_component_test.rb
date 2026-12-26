# frozen_string_literal: true

require "test_helper"

module Ui
  class BadgeComponentTest < ViewComponent::TestCase
    test "labels a record in one grey, as tall in any font, and never breaks" do
      render_inline(BadgeComponent.new(class: "lg:hidden")) { "zh-TW" }

      assert_equal look(:badge, class: "lg:hidden"), page.find("span", text: "zh-TW")[:class]
      assert_selector "span.inline-flex.h-6.text-body-sm.whitespace-nowrap"
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
