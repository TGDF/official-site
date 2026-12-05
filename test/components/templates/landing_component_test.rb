# frozen_string_literal: true

require "test_helper"

module Templates
  class LandingComponentTest < ViewComponent::TestCase
    test "names the page with a visually hidden h1 above its sections" do
      render_inline(LandingComponent.new(title: "合作夥伴")) do |page|
        page.with_section { "Partners" }
        page.with_section(width: :full) { "Band" }
      end

      assert_selector "h1.sr-only", text: "合作夥伴"
      assert_selector "div.container.mx-auto", text: "Partners"
      assert_no_selector "div.container", text: "Band"
      assert_text "Band"
    end

    test "leaves the h1 to a section that carries it" do
      render_inline(LandingComponent.new) { |page| page.with_section { "Speakers" } }

      assert_no_selector "h1"
    end
  end
end
