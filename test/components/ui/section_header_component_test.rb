# frozen_string_literal: true

require "test_helper"

module Ui
  class SectionHeaderComponentTest < ViewComponent::TestCase
    test "puts the title on a ribbon at the given heading level, before a rule" do
      render_inline(SectionHeaderComponent.new(title: "最新消息", level: 2))

      assert_equal DesignSystem.registry.look(:ribbon, size: :lg).split.sort, page.find("div > h2 > span", text: "最新消息")[:class].split.sort
      assert_selector "h2 + hr"
    end

    test "puts a note between the title and the rule" do
      render_inline(SectionHeaderComponent.new(title: "Day 1", note: "2026-07-15", level: 2))

      assert_selector "h2 + span + hr"
      assert_selector "span", text: "2026-07-15"
    end

    test "keeps the caller's layout" do
      render_inline(SectionHeaderComponent.new(title: "Day 1", level: 2, class: "w-full"))

      assert_selector "div.w-full > h2"
    end
  end
end
