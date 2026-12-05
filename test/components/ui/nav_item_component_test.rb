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

    test "is marked current when told so, whatever the request" do
      render_nav_item(current: true)

      assert_selector "a[aria-current=page]"
    end

    test "draws a text entry as a link" do
      render_nav_item

      assert_equal look(:nav_item, variant: :link, content: :text), link_class
    end

    test "draws its icon before its name in a row" do
      render_nav_item(icon: "list")

      assert_selector "a > i.fa-list + span", text: "Home"
      assert_equal look(:nav_item, variant: :link, content: :icon), link_class
    end

    test "stands out as a call to action" do
      render_nav_item(variant: :action)

      assert_equal look(:nav_item, variant: :action, content: :text), link_class
    end

    test "renders nothing when hidden" do
      render_nav_item(visible: false)

      assert_no_selector "a"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort

    def render_nav_item(url: "/", name: "Home", path: "/speakers", **options)
      with_request_url(url) { render_inline(NavItemComponent.new(name:, path:, **options)) }
    end

    def link_class = classes(page.find("a"))
  end
end
