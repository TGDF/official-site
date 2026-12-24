# frozen_string_literal: true

require "test_helper"

module Ui
  class OutlineCardComponentTest < ViewComponent::TestCase
    test "frames the card with an outline, padded, and keeps the caller's layout" do
      render_inline(OutlineCardComponent.new(title: "Pass", level: 3, class: "w-full")) { "Body" }

      assert_equal (look(:surface, variant: :outline, padding: :xl) + [ "w-full" ]).sort, classes(page.find("article"))
    end

    test "centres the title and the action, and leaves the body to align itself" do
      render_inline(OutlineCardComponent.new(title: "Pass", level: 3)) do |card|
        card.with_action { "Buy" }
        "Body"
      end

      assert_equal look(:outline_card, :body), classes(page.find("article > div:not(.text-center)"))
      assert_selector "article > div > h3.text-heading-sm.text-center", text: "Pass"
      assert_equal look(:outline_card, :action), classes(page.find("article > div > div.text-center", text: "Buy"))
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
