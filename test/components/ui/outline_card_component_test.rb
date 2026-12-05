# frozen_string_literal: true

require "test_helper"

module Ui
  class OutlineCardComponentTest < ViewComponent::TestCase
    test "frames the card in the band's foreground with a one-pixel edge" do
      render_inline(OutlineCardComponent.new(title: "Pass", level: 3, class: "mx-4")) { "Body" }

      assert_selector "article.border.border-primary-foreground.mx-4:not(.border-2)"
    end

    test "centres the title, body and action" do
      render_inline(OutlineCardComponent.new(title: "Pass", level: 3)) do |card|
        card.with_action { "Buy" }
        "Body"
      end

      assert_selector "article > div.text-center h3.text-title", text: "Pass"
      assert_selector "article > div > div", text: "Buy"
    end

    test "centres only the title and action of a left-aligned card" do
      render_inline(OutlineCardComponent.new(title: "Plan", level: 3, centered: false)) { |card| card.with_action { "Go" } }

      assert_no_selector "article > div.text-center"
      assert_selector "h3.text-center"
      assert_selector "div.text-center", text: "Go"
    end

    test "spaces its parts with the frame's gap" do
      render_inline(OutlineCardComponent.new(title: "Pass", level: 3)) { "Body" }

      assert_selector "article > div.flex-col.gap-6 > h3:not([class*=mb-])"
    end

    test "leaves out the action foot without an action" do
      render_inline(OutlineCardComponent.new(title: "Streaming", level: 3)) { "Body" }

      assert_no_selector "article > div > div"
    end
  end
end
