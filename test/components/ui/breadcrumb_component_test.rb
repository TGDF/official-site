# frozen_string_literal: true

require "test_helper"

module Ui
  class BreadcrumbComponentTest < ViewComponent::TestCase
    Crumb = Struct.new(:text, :url, :current?)
    HOME = Crumb.new("首頁", "/", false)

    test "links every step above the current page, which the page's title names" do
      render_trail(HOME, Crumb.new("新聞", "/news", false), Crumb.new("報名開始", "/news/open", true))

      assert_equal %w[首頁 新聞], page.all("nav[aria-label='導覽路徑'] li a").map(&:text)
      assert_no_text "報名開始"
    end

    test "separates the steps with a slash hidden from assistive technology" do
      render_trail(HOME, Crumb.new("新聞", "/news", false))

      assert_equal look(:breadcrumb, :separator), classes(page.find("li:first-child span[aria-hidden]", text: "/"))
      assert_no_selector "li:last-child [aria-hidden]"
    end

    test "stays hidden on the home page" do
      render_trail(Crumb.new("首頁", "/", true))

      assert_no_selector "nav"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort

    def render_trail(*breadcrumbs) = render_inline(BreadcrumbComponent.new(breadcrumbs:))
  end
end
