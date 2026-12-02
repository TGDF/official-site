# frozen_string_literal: true

require "test_helper"

class NavItemComponentTest < ViewComponent::TestCase
  test "links to the path" do
    render_nav_item

    assert_link "Home", href: "/speakers"
  end

  test "shows the name" do
    render_nav_item

    assert_text "Home"
  end

  test "is gray when the path is not current" do
    render_nav_item

    assert_selector ".text-gray-500"
  end

  test "is red when the path is current" do
    render_nav_item(url: "/speakers")

    assert_selector ".text-red-500"
  end

  test "sets the configured target" do
    render_nav_item(path: "/", target: "_blank")

    assert_selector "[target=_blank]"
  end

  test "has white text when displayed as a button" do
    render_nav_item(path: "/", button: true)

    assert_selector ".text-white"
  end

  test "has a red background when displayed as a button" do
    render_nav_item(path: "/", button: true)

    assert_selector ".bg-red-500"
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
