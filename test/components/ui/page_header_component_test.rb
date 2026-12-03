# frozen_string_literal: true

require "test_helper"

module Ui
  class PageHeaderComponentTest < ViewComponent::TestCase
    test "titles the page with its description" do
      render_inline(PageHeaderComponent.new(title: "Rooms", description: "Manage every room"))

      assert_selector "h1", text: "Rooms"
      assert_selector "h1 + p", text: "Manage every room"
    end

    test "leaves out a missing description" do
      render_inline(PageHeaderComponent.new(title: "Rooms"))

      assert_no_selector "p"
    end
  end
end
