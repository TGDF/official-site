# frozen_string_literal: true

require "test_helper"

module Ui
  class SiteMarkComponentTest < ViewComponent::TestCase
    test "draws a dot on the primary colour, as phrasing content" do
      render_inline(SiteMarkComponent.new)

      assert_selector "span.size-avatar.rounded-full.bg-primary > span.bg-primary-foreground"
      assert_no_selector "img, div"
    end
  end
end
