# frozen_string_literal: true

require "test_helper"

module Ui
  class BrandMarkComponentTest < ViewComponent::TestCase
    test "draws the mark in the primary colour as phrasing content" do
      render_inline(BrandMarkComponent.new)

      assert_selector "span.rounded-full.bg-primary > span.bg-primary-foreground"
    end
  end
end
