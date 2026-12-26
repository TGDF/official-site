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
      assert_equal look(:empty_state), classes(page.find("div[data-empty] > div"))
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

    test "says in a description what comes next, under a sentence larger than it" do
      render_inline(EmptyStateComponent.new(description: "公布後會更新在這裡")) { "講者名單尚未公布" }

      assert_selector "p.text-heading-md + p.text-body-sm.text-muted-foreground", text: "公布後會更新在這裡"
    end

    test "rests on the ground it is given, dashed only as a place to add to" do
      render_inline(EmptyStateComponent.new) { "尚無新聞" }
      assert_selector "div[data-empty].data-empty\\:border-dashed"

      render_inline(EmptyStateComponent.new(variant: :muted)) { "講者名單尚未公布" }
      assert_selector "div[data-empty].bg-muted:not(.data-empty\\:border-dashed)"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
