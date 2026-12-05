# frozen_string_literal: true

require "test_helper"

module Ui
  class HeadingComponentTest < ViewComponent::TestCase
    test "renders the level at its role" do
      render_inline(HeadingComponent.new(level: 2, role: :display, class: "my-4")) { "Need Help?" }

      assert_selector "h2.text-display.my-4", text: "Need Help?"
    end

    test "titles the page at level 1 and a section below it" do
      render_inline(HeadingComponent.new(level: 1)) { "News" }

      assert_selector "h1.text-headline"

      render_inline(HeadingComponent.new(level: 3)) { "Game" }

      assert_selector "h3.text-title"
    end

    test "takes the primary tone" do
      render_inline(HeadingComponent.new(level: 3, tone: :primary)) { "Game" }

      assert_selector "h3.text-primary"
    end

    test "maps an old size and weight to a role" do
      render_inline(HeadingComponent.new(level: 2, size: "4xl")) { "About" }

      assert_selector "h2.text-display"

      render_inline(HeadingComponent.new(level: 1, size: "2xl")) { "Sign in" }

      assert_selector "h1.text-headline"

      render_inline(HeadingComponent.new(level: 2, size: "2xl", weight: :bold)) { "Game" }

      assert_selector "h2.text-title:not([class*=font-])"
    end

    test "keeps a visually hidden heading in the outline" do
      render_inline(HeadingComponent.new(level: 1, visibility: :visually_hidden)) { "Agenda" }

      assert_selector "h1.sr-only", text: "Agenda", visible: :all
    end

    test "changes only its own classes with each axis" do
      { role: HeadingComponent::ROLES, tone: HeadingComponent::TONES, visibility: HeadingComponent::VISIBILITIES }.each do |axis, values|
        values.keys.each_cons(2) do |first, second|
          assert_equal heading_classes(axis => first) - values[first].to_s.split,
                       heading_classes(axis => second) - values[second].to_s.split, "#{axis} changed another axis"
        end
      end
    end

    private

    def heading_classes(**)
      render_inline(HeadingComponent.new(level: 2, **)) { "Title" }.at_css("h2")[:class].to_s.split
    end
  end
end
