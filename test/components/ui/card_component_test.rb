# frozen_string_literal: true

require "test_helper"

module Ui
  class CardComponentTest < ViewComponent::TestCase
    test "shows its title and description above the content" do
      render_inline(CardComponent.new(title: "Rooms", description: "Manage every room")) { "Body" }

      assert_selector "h2", text: "Rooms"
      assert_selector "p", text: "Manage every room"
      assert_text "Body"
    end

    test "leaves out the header without a title" do
      render_inline(CardComponent.new) { "Body" }

      assert_no_selector "h2"
    end

    test "keeps its title without padding" do
      render_inline(CardComponent.new(title: "Rooms", padding: :none)) { "Body" }

      assert_selector "div > div.gap-6:not(.p-6) h2", text: "Rooms"
    end

    test "outlines a front record without padding of its own" do
      render_inline(CardComponent.new(variant: :outline_subtle, tag: :article, class: "p-6")) { "Speaker" }

      assert_selector "article.border-border-subtle.rounded.p-6", text: "Speaker"
      assert_no_selector "article > div"
    end

    test "sets a filled part apart by its surface, with no edge or corners" do
      render_inline(CardComponent.new(variant: :secondary, tag: :div)) { "Main Hall" }

      assert_selector "div.bg-secondary.text-secondary-foreground:not([class*=border]):not([class*=rounded])", text: "Main Hall"
    end

    test "fills a place still empty and dashes its edge, apart from a dashed frame" do
      render_inline(CardComponent.new(variant: :empty, tag: "agenda-slot")) { "11:00" }
      assert_selector "agenda-slot.border-dashed.border-input.bg-muted.rounded-md", text: "11:00"

      render_inline(CardComponent.new(variant: :dashed, tag: "agenda-tray")) { "待排議程" }
      assert_selector "agenda-tray.border-dashed.border-border:not([class*=bg-])"
    end

    test "pads a raised card more widely" do
      render_inline(CardComponent.new(padding: :lg)) { "Sign in" }

      assert_selector "div.shadow-xs > div.p-8", text: "Sign in"
    end

    test "never clips content wider than the card" do
      render_inline(CardComponent.new) { "Body" }

      assert_selector "div.break-words:not(.overflow-hidden)"
    end

    test "changes only the edge and surface with the variant" do
      raised = frame_classes(variant: :raised, shape: :md, padding: :md)
      outline = frame_classes(variant: :outline, shape: :md, padding: :md)

      assert_equal raised - classes(CardComponent::VARIANTS[:raised]), outline - classes(CardComponent::VARIANTS[:outline])
    end

    test "changes only the radius with the shape" do
      md = frame_classes(shape: :md)
      sm = frame_classes(shape: :sm)

      assert_equal md - classes(CardComponent::SHAPES[:md]), sm - classes(CardComponent::SHAPES[:sm])
    end

    private

    def frame_classes(**)
      classes(render_inline(CardComponent.new(**)) { "Body" }.at_css("*")[:class])
    end

    def classes(string) = string.to_s.split
  end
end
