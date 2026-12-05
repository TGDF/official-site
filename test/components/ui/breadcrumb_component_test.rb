# frozen_string_literal: true

require "test_helper"

module Ui
  class BreadcrumbComponentTest < ViewComponent::TestCase
    Crumb = Struct.new(:text, :url, :current?)

    test "links every step but the current page" do
      render_trail("/speakers")

      assert_link "首頁", href: "/"
      assert_no_link "講者"
    end

    test "marks the current page" do
      render_trail("/speakers")

      assert_selector "nav[aria-label='導覽路徑'] li [aria-current=page]", text: "講者"
    end

    test "separates the steps with a slash hidden from assistive technology" do
      render_trail("/speakers")

      assert_equal look(:breadcrumb, :separator), classes(page.find("li span[aria-hidden]", text: "/"))
      assert_selector "li", count: 2
      assert_no_selector "li:last-child [aria-hidden]"
    end

    test "stays hidden on the home page" do
      render_trail("/")

      assert_no_selector "nav"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort

    def render_trail(url)
      trail = [ Crumb.new("首頁", "/", false), Crumb.new("講者", "/speakers", true) ]
      with_request_url(url) { render_inline(BreadcrumbComponent.new(breadcrumbs: trail)) }
    end
  end
end
