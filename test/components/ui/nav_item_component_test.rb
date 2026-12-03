# frozen_string_literal: true

require "test_helper"

module Ui
  class NavItemComponentTest < ViewComponent::TestCase
    test "links to the path" do
      render_nav_item

      assert_link "Home", href: "/speakers"
    end

    test "shows the name" do
      render_nav_item

      assert_text "Home"
    end

    test "is muted when the path is not current" do
      render_nav_item

      assert_selector ".text-muted-foreground"
    end

    test "is primary when the path is current" do
      render_nav_item(url: "/speakers")

      assert_selector ".text-primary"
    end

    test "sets the configured target" do
      render_nav_item(path: "/", target: "_blank")

      assert_selector "[target=_blank]"
    end

    test "has primary foreground text when displayed as a button" do
      render_nav_item(path: "/", button: true)

      assert_selector ".text-primary-foreground"
    end

    test "has a primary background when displayed as a button" do
      render_nav_item(path: "/", button: true)

      assert_selector ".bg-primary"
    end

    test "is rounded when displayed as a button" do
      render_nav_item(path: "/", button: true)

      assert_selector ".rounded"
    end

    private

    def render_nav_item(url: "/", name: "Home", path: "/speakers", **options)
      with_request_url(url) { render_inline(NavItemComponent.new(name:, path:, **options)) }
    end
  end
end
