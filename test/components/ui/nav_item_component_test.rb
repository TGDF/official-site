# frozen_string_literal: true

require "test_helper"

module Ui
  class NavItemComponentTest < ViewComponent::TestCase
    test "links to the path" do
      render_nav_item

      assert_link "Home", href: "/speakers"
    end

    test "is not marked current when the path is not current" do
      render_nav_item

      assert_no_selector "a[aria-current]"
    end

    test "is marked as the current page when the path is current" do
      render_nav_item(url: "/speakers")

      assert_selector "a[aria-current=page]", text: "Home"
    end

    test "sets the configured target" do
      render_nav_item(path: "/", target: "_blank")

      assert_selector "[target=_blank]"
    end

    test "has a primary background when displayed as a button" do
      render_nav_item(path: "/", variant: :button)

      assert_selector "a.bg-primary.text-primary-foreground"
    end

    test "changes only its colour between a link and a button" do
      link = link_classes(variant: :link)
      button = link_classes(variant: :button)

      assert_equal link - NavItemComponent::VARIANTS[:link].split, button - NavItemComponent::VARIANTS[:button].split
    end

    test "renders nothing when hidden" do
      render_nav_item(visible: false)

      assert_no_selector "li"
    end

    private

    def render_nav_item(url: "/", name: "Home", path: "/speakers", **options)
      with_request_url(url) { render_inline(NavItemComponent.new(name:, path:, **options)) }
    end

    def link_classes(**options)
      render_nav_item(**options).at_css("a")["class"].split
    end
  end
end
