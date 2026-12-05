# frozen_string_literal: true

require "test_helper"

module Ui
  class BrandMarkComponentTest < ViewComponent::TestCase
    test "draws the avatar without a picture" do
      assert_equal render_inline(AvatarComponent.new).to_html, render_inline(BrandMarkComponent.new).to_html
    end
  end
end
