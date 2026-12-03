# frozen_string_literal: true

require "test_helper"

module Ui
  class HeadingComponentTest < ViewComponent::TestCase
    test "renders the level with its size and weight" do
      render_inline(HeadingComponent.new(level: 2, size: "2xl", class: "my-4")) { "Need Help?" }

      assert_selector "h2.font-semibold.text-2xl.my-4", text: "Need Help?"
    end

    test "sets the section size antialiased" do
      render_inline(HeadingComponent.new(level: 2, size: "4xl")) { "About" }

      assert_selector "h2.text-4xl.antialiased"
    end

    test "takes the primary tone and a bold weight" do
      render_inline(HeadingComponent.new(level: 3, tone: :primary, weight: :bold)) { "Game" }

      assert_selector "h3.text-primary.font-bold"
    end

    test "keeps a visually hidden heading in the outline" do
      render_inline(HeadingComponent.new(level: 1, visibility: :visually_hidden)) { "Agenda" }

      assert_selector "h1.sr-only", text: "Agenda", visible: :all
    end
  end
end
