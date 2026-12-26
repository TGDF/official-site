# frozen_string_literal: true

require "test_helper"

module Ui
  class BadgeComponentTest < ViewComponent::TestCase
    test "labels a record, as tall in any font, and never breaks" do
      render_inline(BadgeComponent.new(class: "lg:hidden")) { "zh-TW" }

      assert_equal look(:badge, class: "lg:hidden"), page.find("span", text: "zh-TW")[:class]
      assert_selector "span.inline-flex.h-6.text-body-sm.whitespace-nowrap"
      assert_no_selector "svg"
    end

    test "leads the label a reader looks for with its icon, in the year's bright colour" do
      render_inline(BadgeComponent.new(tone: :secondary, icon: "languages")) { "EN → ZH" }

      assert_equal look(:badge, tone: :secondary), page.find("span", text: "EN → ZH")[:class]
      assert_selector "span > svg[data-icon=languages]:first-child"
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
