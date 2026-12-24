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
      assert_nil page.find("div", text: "Strip")[:class]
    end

    test "leaves the h1 to a section that carries it" do
      render_inline(LandingComponent.new) { |page| page.with_section { "Speakers" } }

      assert_no_selector "h1"
    end

    test "spaces a section by its rhythm and keeps its own element, id and layout" do
      render_inline(LandingComponent.new) do |page|
        page.with_section(tag: :section, id: "sponsors", rhythm: :page, class: "empty:hidden") { "Sponsors" }
      end

      assert_equal look(:landing, rhythm: :page, class: "empty:hidden"), page.find("section#sponsors", text: "Sponsors")[:class]
    end

    test "insets a section by the gutter with the container inside" do
      render_inline(LandingComponent.new) { |page| page.with_section(width: :inset, rhythm: :section) { "News" } }

      assert_equal look(:landing, width: :inset, rhythm: :section), page.find("div > div", text: "News").find(:xpath, "..")[:class]
      assert_equal look(:landing, :inner, width: :inset), page.find("div > div", text: "News")[:class]
    end

    private

    def look(...) = ApplicationController.helpers.look(...)
  end
end
