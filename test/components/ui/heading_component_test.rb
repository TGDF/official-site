# frozen_string_literal: true

require "test_helper"

module Ui
  class HeadingComponentTest < ViewComponent::TestCase
    test "renders the level with its size and weight" do
      render_inline(HeadingComponent.new(level: 2, size: "2xl", class: "my-4")) { "Need Help?" }

      assert_selector "h2.font-semibold.text-2xl.my-4", text: "Need Help?"
    end

    test "takes the primary tone and a bold weight" do
      render_inline(HeadingComponent.new(level: 3, tone: :primary, weight: :bold)) { "Game" }

      assert_selector "h3.text-primary.font-bold"
    end

    test "keeps a visually hidden heading in the outline" do
      render_inline(HeadingComponent.new(level: 1, visibility: :visually_hidden)) { "Agenda" }

      assert_selector "h1.sr-only", text: "Agenda", visible: :all
    end

    test "changes only its own classes with each axis" do
      { size: HeadingComponent::SIZES, tone: HeadingComponent::TONES, weight: HeadingComponent::WEIGHTS,
        visibility: HeadingComponent::VISIBILITIES }.each do |axis, values|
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
