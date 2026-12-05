# frozen_string_literal: true

require "test_helper"

module Ui
  class LinkComponentTest < ViewComponent::TestCase
    test "rounds its focus ring to the image it wraps" do
      render_inline(LinkComponent.new(href: "/", variant: :image)) { "Logo" }

      assert_selector "a.inline-block.rounded-control", text: "Logo"
    end

    test "underlines on hover by default" do
      render_inline(LinkComponent.new(href: "/news/1")) { "Read" }

      assert_selector "a[href='/news/1'].text-primary.hover\\:underline", text: "Read"
    end

    test "keeps extra classes and attributes" do
      render_inline(LinkComponent.new(href: "mailto:a@b.c", variant: :emphasis, class: "underline", target: "_blank")) { "Mail" }

      assert_selector "a.underline.hover\\:text-primary-hover[target=_blank]", text: "Mail"
    end

    test "underlines an inline link" do
      render_inline(LinkComponent.new(href: "mailto:a@b.c", variant: :inline)) { "Mail" }

      assert_selector "a.underline.text-primary", text: "Mail"
    end

    test "every variant shares the colour and keyboard focus" do
      LinkComponent::VARIANTS.each_key do |variant|
        render_inline(LinkComponent.new(href: "/", variant:)) { "Go" }

        assert_selector "a.text-primary.focus-visible\\:ring-2"
      end
    end
  end
end
