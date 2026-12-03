# frozen_string_literal: true

require "test_helper"

module Ui
  class AvatarComponentTest < ViewComponent::TestCase
    test "rounds the picture" do
      render_inline(AvatarComponent.new(src: "/me.png"))

      assert_selector "div.rounded-full img[src='/me.png'][alt='']"
    end
  end
end
