# frozen_string_literal: true

require "test_helper"

module Ui
  class TextComponentTest < ViewComponent::TestCase
    test "mutes text at its container's role by default" do
      render_inline(TextComponent.new) { "Producer" }

      assert_equal look(:text), page.find("span", text: "Producer")[:class]
      assert_selector "span.text-muted-foreground"
    end

    test "takes a tone, a role and a tag" do
      render_inline(TextComponent.new(tone: :primary, size: :md, tag: :p)) { "Producer" }

      assert_selector "p.text-primary.text-body"
    end

    test "sets the weight on text in the page's own colour" do
      render_inline(TextComponent.new(tone: :inherit, size: :sm, weight: :strong)) { "TGDF" }

      assert_selector "span.text-body-sm.font-semibold:not([class*=foreground])"
    end

    test "labels a field at the label role and hints at the caption role" do
      render_inline(TextComponent.new(tag: :label, size: :sm, weight: :strong, tone: :inherit, for: "room_name")) { "Name" }

      assert_selector "label[for=room_name].text-body-sm.font-semibold:not([class*=foreground])", text: "Name"

      render_inline(TextComponent.new(tag: :p, size: :sm)) { "Leave blank to keep" }

      assert_selector "p.text-body-sm.text-muted-foreground", text: "Leave blank to keep"
    end

    test "aligns and flows the text, with the caller's layout" do
      render_inline(TextComponent.new(align: :right, flow: :truncate, class: "block")) { "10:00" }

      assert_selector "span.text-right.truncate.block"
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
