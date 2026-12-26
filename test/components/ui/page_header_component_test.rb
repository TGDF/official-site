# frozen_string_literal: true

require "test_helper"

module Ui
  class PageHeaderComponentTest < ViewComponent::TestCase
    test "titles the page with its description" do
      render_inline(PageHeaderComponent.new(title: "Rooms", description: "Manage every room"))

      assert_selector "h1.text-heading-lg", text: "Rooms"
      assert_equal look(:page_header, :description), classes(page.find("h1 + p", text: "Manage every room"))
    end

    test "leaves out a missing description" do
      render_inline(PageHeaderComponent.new(title: "Rooms"))

      assert_no_selector "p"
    end

    test "counts its records and offers its actions" do
      render_inline(PageHeaderComponent.new(title: "Rooms", count: 12)) { |header| header.with_action(href: "/new") { "New" } }

      assert_text "12 筆"
      assert_link "New", href: "/new"
    end

    test "leaves out the count and the actions it does not have" do
      render_inline(PageHeaderComponent.new(title: "Rooms"))

      assert_no_text "筆"
      assert_equal "Rooms", page.text.strip
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
