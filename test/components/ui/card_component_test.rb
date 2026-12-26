# frozen_string_literal: true

require "test_helper"

module Ui
  class CardComponentTest < ViewComponent::TestCase
    test "lies on an offset plate and keeps the caller's layout" do
      render_inline(CardComponent.new(title: "Pass", level: 3, class: "w-full")) { "Body" }

      assert_equal (look(:surface, variant: :offset) + look(:card) + [ "w-full" ]).sort, classes(page.find("article"))
    end

    test "titles itself on a ribbon at the given heading level" do
      render_inline(CardComponent.new(title: "Pass", level: 3)) { "Body" }

      assert_equal look(:ribbon, size: :md), classes(page.find("article > h3 > span", text: "Pass"))
    end

    test "rules its action off from its body" do
      render_inline(CardComponent.new(title: "Pass", level: 3)) do |card|
        card.with_action { "Buy" }
        "Body"
      end

      assert_selector "article > div", text: "Body"
      assert_selector "article > div:has(> hr:first-child)", text: "Buy"
    end

    test "leaves out the foot without an action" do
      render_inline(CardComponent.new(title: "Streaming", level: 3)) { "Body" }

      assert_no_selector "article hr"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
