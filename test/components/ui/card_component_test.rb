# frozen_string_literal: true

require "test_helper"

module Ui
  class CardComponentTest < ViewComponent::TestCase
    test "shows its title and description above the content" do
      render_inline(CardComponent.new(title: "Rooms", description: "Manage every room")) { "Body" }

      assert_selector "h2", text: "Rooms"
      assert_selector "p", text: "Manage every room"
      assert_text "Body"
    end

    test "leaves out the header without a title" do
      render_inline(CardComponent.new) { "Body" }

      assert_no_selector "h2"
    end

    test "outlines a front record without padding of its own" do
      render_inline(CardComponent.new(variant: :outline_subtle, tag: :article, class: "p-6")) { "Speaker" }

      assert_selector "article.border-border-subtle.rounded.p-6", text: "Speaker"
      assert_no_selector "article > div"
    end

    test "pads a raised card more widely" do
      render_inline(CardComponent.new(padding: :lg)) { "Sign in" }

      assert_selector "div.shadow-xs > div.p-8", text: "Sign in"
    end
  end
end
