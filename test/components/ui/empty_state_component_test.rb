# frozen_string_literal: true

require "test_helper"

module Ui
  class EmptyStateComponentTest < ViewComponent::TestCase
    test "says the list has nothing in it" do
      render_inline(EmptyStateComponent.new) { "尚無新聞" }

      assert_selector "p", text: "尚無新聞"
    end

    test "marks its place as empty" do
      render_inline(EmptyStateComponent.new) { "尚無新聞" }

      assert_selector "div[data-empty]", text: "尚無新聞"
    end

    test "offers the button that adds the first entry" do
      render_inline(EmptyStateComponent.new) do |empty|
        empty.with_action(href: "/admin/news/new") { "新增新聞" }
        "尚無新聞"
      end

      assert_link "新增新聞", href: "/admin/news/new"
    end

    test "leaves out the button where nothing can be added" do
      render_inline(EmptyStateComponent.new) { "尚無新聞" }

      assert_no_selector "a, button"
    end
  end
end
