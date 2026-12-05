# frozen_string_literal: true

require "test_helper"

class LooksHelperTest < ActionView::TestCase
  test "names a look and adds the caller's layout" do
    assert_equal "#{DesignSystem.registry.look(:stack, gap: :part)} lg:hidden", look(:stack, gap: :part, class: "lg:hidden")
  end

  test "refuses a look written by the caller" do
    assert_raises(DesignSystem::Registry::Error) { look(:stack, class: "text-primary") }
  end

  test "marks an element for tests only in the test environment" do
    assert_equal({ data: { testid: "game-name" } }, test_id("game-name"))
  end
end
