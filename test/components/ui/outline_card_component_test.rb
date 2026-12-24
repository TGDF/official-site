# frozen_string_literal: true

require "test_helper"

module Ui
  class OutlineCardComponentTest < ViewComponent::TestCase
    test "frames the card with a strong outline, padded, and keeps the caller's layout" do
      render_inline(OutlineCardComponent.new(title: "Pass", level: 3, class: "w-full")) { "Body" }

      assert_equal (look(:surface, variant: :outline_strong, padding: :region) + [ "w-full" ]).sort, classes(page.find("article"))
    end

    test "centres the title, body and action" do
      render_inline(OutlineCardComponent.new(title: "Pass", level: 3)) do |card|
        card.with_action { "Buy" }
        "Body"
      end

      assert_equal look(:outline_card, :body, centered: true), classes(page.find("article > div"))
      assert_selector "article > div > h3.text-headline", text: "Pass"
      assert_equal look(:outline_card, :action, centered: true), classes(page.find("article > div > div", text: "Buy"))
    end

    test "centres only the title and action of a left-aligned card" do
      render_inline(OutlineCardComponent.new(title: "Plan", level: 3, centered: false)) { |card| card.with_action { "Go" } }

      assert_equal look(:outline_card, :body, centered: false), classes(page.find("article > div"))
      assert_equal look(:outline_card, :action, centered: false), classes(page.find("article > div > div", text: "Go"))
    end

    test "leaves out the action foot without an action" do
      render_inline(OutlineCardComponent.new(title: "Streaming", level: 3)) { "Body" }

      assert_no_selector "article > div > div"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
