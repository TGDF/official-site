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

    test "takes the smallest size and a medium weight" do
      render_inline(TextComponent.new(tone: :default, size: :xs, weight: :medium)) { "10:00" }

      assert_selector "span.text-xs.font-medium", text: "10:00"
    end

    test "changes only its own classes with each axis" do
      { tone: TextComponent::TONES, size: TextComponent::SIZES, weight: TextComponent::WEIGHTS }.each do |axis, values|
        values.keys.each_cons(2) do |first, second|
          assert_equal text_classes(axis => first) - values[first].to_s.split,
                       text_classes(axis => second) - values[second].to_s.split, "#{axis} changed another axis"
        end
      end
    end

    private

    def text_classes(**axis)
      text = TextComponent.new(**{ tone: :primary, size: :sm, weight: :semibold }.merge(axis))
      render_inline(text) { "Text" }.at_css("span")[:class].to_s.split
    end
  end
end
