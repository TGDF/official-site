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

    test "renders a primary Button when displayed as a button" do
      render_nav_item(path: "/", variant: :button)

      assert_selector "li > a.bg-primary.text-primary-foreground", text: "Home"
    end

    test "changes only its box between sizes" do
      small = link_classes(size: :sm)
      large = link_classes(size: :lg)

      assert_equal small - NavItemComponent::SIZES[:sm].split, large - NavItemComponent::SIZES[:lg].split
    end

    test "is marked current when told so, whatever the request" do
      render_nav_item(current: true)

      assert_selector "a[aria-current=page].aria-current\\:bg-selected"
    end

    test "draws its icon before its name" do
      render_nav_item(icon: "list")

      assert_selector "a > i.fa-list + span", text: "Home"
    end

    test "stands alone outside a list" do
      render_nav_item(list_item: false)

      assert_no_selector "li"
      assert_link "Home"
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
