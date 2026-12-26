# frozen_string_literal: true

require "test_helper"

module Ui
  class LinkComponentTest < ViewComponent::TestCase
    test "underlines on hover by default" do
      render_inline(LinkComponent.new(href: "/news/1")) { "Read" }

      assert_equal look(:link), page.find("a[href='/news/1']", text: "Read")[:class]
      assert_selector "a.text-link.decoration-transparent.hover\\:decoration-current"
    end

    test "keeps the caller's layout and attributes" do
      render_inline(LinkComponent.new(href: "mailto:a@b.c", underline: :none, class: "w-full", target: "_blank")) { "Mail" }

      assert_selector "a.w-full.hover\\:text-foreground[target=_blank]", text: "Mail"
    end

    test "underlines a link inside a sentence" do
      render_inline(LinkComponent.new(href: "mailto:a@b.c", underline: :always)) { "Mail" }

      assert_selector "a.underline.text-link", text: "Mail"
    end

    test "keeps the colour of the title it is" do
      render_inline(LinkComponent.new(href: "/", tone: :inherit)) { "Title" }

      assert_selector "a.hover\\:text-link:not(.text-link)", text: "Title"
    end

    test "stretches a record's title over the record, marked for the parts holding it" do
      render_inline(LinkComponent.new(href: "/", tone: :monochrome, stretched: true)) { "Title" }

      assert_selector "a[data-stretched].after\\:absolute.after\\:inset-0:not(.hover\\:text-link)", text: "Title"

      render_inline(LinkComponent.new(href: "/")) { "Title" }

      assert_no_selector "a[data-stretched]"
    end

    test "every link shares the colour, at rest and under the pointer, and keyboard focus" do
      %i[hover always quiet none].each do |underline|
        render_inline(LinkComponent.new(href: "/", underline:)) { "Go" }

        assert_selector "a.text-link.hover\\:text-foreground.focus-visible\\:outline-thick"
      end
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
