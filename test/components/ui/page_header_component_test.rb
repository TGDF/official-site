# frozen_string_literal: true

require "test_helper"

module Ui
  class PageHeaderComponentTest < ViewComponent::TestCase
    test "titles the page with its description" do
      render_inline(PageHeaderComponent.new(title: "Rooms", description: "Manage every room"))

      assert_selector "h1.text-heading-lg", text: "Rooms"
      assert_equal look(:page_header, :description, context: :page), classes(page.find("h1 + p", text: "Manage every room"))
    end

    test "sets its description as a caption on a surface" do
      render_inline(PageHeaderComponent.new(title: "TGDF", description: "使用通行金鑰", context: :card))

      assert_equal look(:page_header, :description, context: :card), classes(page.find("h1 + p", text: "使用通行金鑰"))
    end

    test "leaves out a missing description" do
      render_inline(PageHeaderComponent.new(title: "Rooms"))

      assert_no_selector "p"
    end

    test "leaves the space after it to the page" do
      render_inline(PageHeaderComponent.new(title: "Rooms"))

      assert_equal look(:page_header), classes(page.find("div:has(> h1)"))
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
