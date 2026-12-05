# frozen_string_literal: true

require "test_helper"

module Ui
  class TextComponentTest < ViewComponent::TestCase
    test "mutes text at its container's role by default" do
      render_inline(TextComponent.new) { "Producer" }

      assert_equal "text-muted-foreground", page.find("span", text: "Producer")[:class]
    end

    test "takes a tone, a role and a tag" do
      render_inline(TextComponent.new(tone: :primary, role: :body, tag: :p)) { "Producer" }

      assert_selector "p.text-primary.text-body"
    end

    test "sets the weight on foreground text" do
      render_inline(TextComponent.new(tone: :default, role: :label, weight: :semibold)) { "TGDF" }

      assert_selector "span.text-label.font-semibold:not([class*=foreground])"
    end

    test "maps an old size and tone to a role and a tone" do
      render_inline(TextComponent.new(tone: :subtle, size: :xs)) { "10:00" }

      assert_selector "span.text-caption.text-muted-foreground", text: "10:00"

      render_inline(TextComponent.new(tone: :default, size: :lg)) { "TGDF" }

      assert_selector "span.text-label", text: "TGDF"
    end

    test "changes only its own classes with each axis" do
      { tone: TextComponent::TONES, role: TextComponent::ROLES, weight: TextComponent::WEIGHTS }.each do |axis, values|
        values.keys.each_cons(2) do |first, second|
          assert_equal text_classes(axis => first) - values[first].to_s.split,
                       text_classes(axis => second) - values[second].to_s.split, "#{axis} changed another axis"
        end
      end
    end

    private

    def text_classes(**axis)
      text = TextComponent.new(**{ tone: :primary, role: :caption, weight: :semibold }.merge(axis))
      render_inline(text) { "Text" }.at_css("span")[:class].to_s.split
    end
  end
end
