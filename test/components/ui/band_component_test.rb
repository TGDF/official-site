# frozen_string_literal: true

require "test_helper"

module Ui
  class BandComponentTest < ViewComponent::TestCase
    test "fills a strip with the primary colour" do
      render_inline(BandComponent.new(tag: :h1, padding: :sm)) { "Gold" }

      assert_selector "h1.bg-primary.text-primary-foreground.px-4.py-2", text: "Gold"
    end

    test "changes only the padding with the padding" do
      none = band_classes(padding: :none)
      large = band_classes(padding: :lg)

      assert_equal none, large - BandComponent::PADDINGS[:lg].split
    end

    private

    def band_classes(**)
      render_inline(BandComponent.new(**)) { "Plans" }.at_css("div")[:class].split
    end
  end
end
