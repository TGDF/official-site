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
      render_inline(LinkComponent.new(href: "/", underline: :none, class: "inline-block")) { "Logo" }

      assert_selector "a.inline-block.rounded-md", text: "Logo"
    end

    test "keeps the caller's layout and attributes" do
      render_inline(LinkComponent.new(href: "mailto:a@b.c", underline: :none, class: "w-full", target: "_blank")) { "Mail" }

      assert_selector "a.w-full.hover\\:text-link-hover[target=_blank]", text: "Mail"
    end

    test "underlines a link inside a sentence" do
      render_inline(LinkComponent.new(href: "mailto:a@b.c", underline: :always)) { "Mail" }

      assert_selector "a.underline.text-primary", text: "Mail"
    end

    test "every link shares the colour, at rest and under the pointer, and keyboard focus" do
      %i[hover always none].each do |underline|
        render_inline(LinkComponent.new(href: "/", underline:)) { "Go" }

        assert_selector "a.text-primary.hover\\:text-link-hover.focus-visible\\:ring-thick"
      end
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
