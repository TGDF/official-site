# frozen_string_literal: true

require "test_helper"

module Ui
  class PageHeaderComponentTest < ViewComponent::TestCase
    test "titles the page with its description" do
      render_inline(PageHeaderComponent.new(title: "Rooms", description: "Manage every room"))

      assert_selector "h1.text-headline", text: "Rooms"
      assert_selector "h1 + p.text-muted-foreground", text: "Manage every room"
    end

    test "leaves out a missing description" do
      render_inline(PageHeaderComponent.new(title: "Rooms"))

      assert_no_selector "p"
    end

    test "leaves the space after it to the page" do
      render_inline(PageHeaderComponent.new(title: "Rooms"))

      assert_selector "div.gap-2:not([class*=mb-])"
    end
  end
end
