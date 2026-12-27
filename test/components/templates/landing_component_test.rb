# frozen_string_literal: true

require "test_helper"

module Templates
  class LandingComponentTest < ViewComponent::TestCase
    test "names the page with a visually hidden h1 above its sections" do
      render_inline(LandingComponent.new(title: "合作夥伴")) do |page|
        page.with_section { "Partners" }
        page.with_section(width: :full) { "Strip" }
      end

      assert_selector "h1.sr-only", text: "合作夥伴"
      assert_equal look(:landing, width: :contained), page.find("div", text: "Partners")[:class]
      assert_equal look(:landing, width: :full), page.find("div", text: "Strip")[:class]
    end

    test "leaves the h1 to a section that carries it" do
      render_inline(LandingComponent.new) { |page| page.with_section { "Speakers" } }

      assert_no_selector "h1"
    end

    test "spaces a section above and below and keeps its own element, id and layout" do
      render_inline(LandingComponent.new) do |page|
        page.with_section(tag: :section, id: "sponsors", spacing: 8, class: "empty:hidden") { "Sponsors" }
      end

      assert_equal look(:landing, spacing: 8, class: "empty:hidden"), page.find("section#sponsors", text: "Sponsors")[:class]
    end

    private

    def look(...) = ApplicationController.helpers.look(...)
  end
end
