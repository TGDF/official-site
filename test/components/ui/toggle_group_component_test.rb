# frozen_string_literal: true

require "test_helper"

module Ui
  class ToggleGroupComponentTest < ViewComponent::TestCase
    test "names a group whose options may all be pressed, each a button with its count" do
      render_inline(ToggleGroupComponent.new(label: "類型", data: { kind: "tag" })) do |group|
        group.with_toggle(value: 1, count: 3) { "程式" }
        group.with_toggle(value: 2) { "視覺" }
      end

      assert_selector "ui-toggle-group[multiple][aria-label='類型'][data-kind=tag] > ui-toggle", count: 2
      assert_equal [ "程式 3", "視覺" ], page.all("ui-toggle button[type=button]").map { _1.text.squish }
      assert_selector "p[aria-hidden=true]", text: "類型"
    end
  end
end
