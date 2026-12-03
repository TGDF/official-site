# frozen_string_literal: true

require "test_helper"

module Ui
  class CardComponentTest < ViewComponent::TestCase
    test "shows its title and description above the content" do
      render_inline(CardComponent.new(title: "Rooms", description: "Manage every room")) { "Body" }

      assert_selector "h3", text: "Rooms"
      assert_selector "p", text: "Manage every room"
      assert_text "Body"
    end

    test "leaves out the header without a title" do
      render_inline(CardComponent.new) { "Body" }

      assert_no_selector "h3"
    end
  end
end
