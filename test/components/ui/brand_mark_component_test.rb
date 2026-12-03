# frozen_string_literal: true

require "test_helper"

module Ui
  class BrandMarkComponentTest < ViewComponent::TestCase
    test "draws the mark in the primary colour" do
      render_inline(BrandMarkComponent.new)

      assert_selector "div.rounded-full.bg-primary > div.bg-primary-foreground"
    end
  end
end
