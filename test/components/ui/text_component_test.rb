# frozen_string_literal: true

require "test_helper"

module Ui
  class TextComponentTest < ViewComponent::TestCase
    test "mutes text by default" do
      render_inline(TextComponent.new) { "Producer" }

      assert_selector "span.text-muted-foreground", text: "Producer"
    end

    test "takes a tone, a size and a tag" do
      render_inline(TextComponent.new(tone: :primary, size: :sm, tag: :p)) { "Producer" }

      assert_selector "p.text-primary.text-sm"
    end

    test "sets the weight on foreground text" do
      render_inline(TextComponent.new(tone: :default, size: :lg, weight: :semibold)) { "TGDF" }

      assert_selector "span.text-lg.font-semibold:not([class*=foreground])"
    end
  end
end
