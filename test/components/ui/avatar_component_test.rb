# frozen_string_literal: true

require "test_helper"

module Ui
  class AvatarComponentTest < ViewComponent::TestCase
    test "rounds the picture" do
      render_inline(AvatarComponent.new(src: "/me.png"))

      assert_selector "span.size-avatar.rounded-pill img[src='/me.png'][alt=''][width='32'][height='32']"
      assert_no_selector "img[srcset]"
    end

    test "asks a callable source for its 1x and 2x pictures" do
      render_inline(AvatarComponent.new(src: ->(size) { "/me.png?s=#{size}" }))

      assert_selector "img[src='/me.png?s=32'][srcset='/me.png?s=64 2x']"
    end

    test "draws the site's mark without a picture, as phrasing content" do
      render_inline(AvatarComponent.new)

      assert_selector "span.size-avatar.rounded-pill.bg-primary > span.bg-primary-foreground"
      assert_no_selector "img, div"
    end
  end
end
