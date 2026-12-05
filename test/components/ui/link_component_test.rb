# frozen_string_literal: true

require "test_helper"

module Ui
  class LinkComponentTest < ViewComponent::TestCase
    test "underlines on hover by default" do
      render_inline(LinkComponent.new(href: "/news/1")) { "Read" }

      assert_equal look(:link), page.find("a[href='/news/1']", text: "Read")[:class]
      assert_selector "a.text-primary.hover\\:underline"
    end

    test "rounds its focus ring to the image it wraps" do
      render_inline(LinkComponent.new(href: "/", variant: :image)) { "Logo" }

      assert_selector "a.inline-block.rounded-surface", text: "Logo"
    end

    test "keeps the caller's layout and attributes" do
      render_inline(LinkComponent.new(href: "mailto:a@b.c", variant: :emphasis, align: :start, class: "w-full", target: "_blank")) { "Mail" }

      assert_selector "a.w-full.text-start.hover\\:text-link-hover[target=_blank]", text: "Mail"
    end

    test "underlines an inline link" do
      render_inline(LinkComponent.new(href: "mailto:a@b.c", variant: :inline)) { "Mail" }

      assert_selector "a.underline.text-primary", text: "Mail"
    end

    test "every variant shares the colour and keyboard focus" do
      %i[underline emphasis inline image].each do |variant|
        render_inline(LinkComponent.new(href: "/", variant:)) { "Go" }

        assert_selector "a.text-primary.focus-visible\\:ring-focus"
      end
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
