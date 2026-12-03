# frozen_string_literal: true

require "test_helper"

module Ui
  class BandComponentTest < ViewComponent::TestCase
    test "fills a strip with the primary colour" do
      render_inline(BandComponent.new(tag: :h1, class: "px-4 py-2")) { "Gold" }

      assert_selector "h1.bg-primary.text-primary-foreground.px-4", text: "Gold"
    end
  end
end
