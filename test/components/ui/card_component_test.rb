# frozen_string_literal: true

require "test_helper"

module Ui
  class CardComponentTest < ViewComponent::TestCase
    test "shows its title and description above the content" do
      render_inline(CardComponent.new(title: "Rooms", description: "Manage every room")) { "Body" }

      assert_selector "h2.text-title", text: "Rooms"
      assert_selector "p.text-body", text: "Manage every room"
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

    test "rests a raised card on the page" do
      render_inline(CardComponent.new) { "Body" }

      assert_selector "div.bg-card.shadow-raised.rounded-surface > div.p-6", text: "Body"
    end

    test "lifts a floating panel above the page and a modal one above everything" do
      render_inline(CardComponent.new(variant: :floating)) { "Menu" }
      assert_selector "div.bg-popover.shadow-floating.rounded-surface", text: "Menu"

      render_inline(CardComponent.new(variant: :modal)) { "Dialog" }
      assert_selector "div.bg-popover.shadow-modal.rounded-surface", text: "Dialog"
    end

    test "lays a flat panel or a track on the page without a shadow" do
      render_inline(CardComponent.new(variant: :flat, tag: :aside)) { "Sidebar" }
      assert_selector "aside.bg-card:not([class*=shadow-])", text: "Sidebar"

      render_inline(CardComponent.new(variant: :muted, shape: :surface)) { "Track" }
      assert_selector "div.bg-muted.rounded-surface:not([class*=shadow-])", text: "Track"
    end

    test "outlines a record without padding of its own" do
      render_inline(CardComponent.new(variant: :outline, tag: :article, class: "p-6")) { "Speaker" }

      assert_selector "article.border.border-border.rounded-surface.p-6", text: "Speaker"
      assert_no_selector "article > div"
    end

    test "outlines a part on the primary band in the band's foreground, square like the band" do
      render_inline(CardComponent.new(variant: :outline_inverse, tag: :article)) { "Pass" }

      assert_selector "article.border.border-primary-foreground.rounded-none:not(.border-2)", text: "Pass"
    end

    test "sets a filled part apart by its surface, with no edge or corners" do
      render_inline(CardComponent.new(variant: :secondary, tag: :div)) { "Main Hall" }

      assert_selector "div.bg-secondary.text-secondary-foreground.rounded-none:not(.border)", text: "Main Hall"
    end

    test "draws a place with nothing in it yet from its empty state" do
      render_inline(CardComponent.new(variant: :outline, tag: "agenda-slot", data: { empty: true })) { "11:00" }

      assert_selector "agenda-slot[data-empty].border.data-empty\\:border-dashed.data-empty\\:bg-muted", text: "11:00"
    end

    test "dashes a frame that gathers items, without a surface" do
      render_inline(CardComponent.new(variant: :dashed, tag: "agenda-tray")) { "待排議程" }

      assert_selector "agenda-tray.border-dashed.border-border:not(.bg-muted):not(.bg-card):not([data-empty])"
    end

    test "pads a raised card more widely" do
      render_inline(CardComponent.new(padding: :lg)) { "Sign in" }

      assert_selector "div.shadow-raised > div.p-8", text: "Sign in"
    end

    test "never clips content wider than the card" do
      render_inline(CardComponent.new) { "Body" }

      assert_selector "div.break-words:not(.overflow-hidden)"
    end

    test "maps the old variants and shapes onto the new ones" do
      assert_equal frame_classes(variant: :outline, shape: :surface), frame_classes(variant: :outline_subtle, shape: :sm)
      assert_equal frame_classes(variant: :muted, shape: :surface), frame_classes(variant: :muted, shape: :md)
      assert_equal frame_classes(variant: :secondary), frame_classes(variant: :secondary, shape: :square)

      render_inline(CardComponent.new(variant: :empty, tag: "agenda-slot", data: { update_url: "/slots/1" })) { "11:00" }
      assert_selector "agenda-slot[data-empty][data-update-url='/slots/1'].border.border-border.rounded-surface"
    end

    test "changes only the edge and surface with the variant" do
      raised = frame_classes(variant: :raised, shape: :surface, padding: :md)

      (CardComponent::VARIANTS.keys - [ :raised ]).each do |variant|
        other = frame_classes(variant:, shape: :surface, padding: :md)

        assert_equal raised - classes(CardComponent::VARIANTS[:raised]), other - classes(CardComponent::VARIANTS[variant])
      end
    end

    test "changes only the radius with the shape" do
      surface = frame_classes(shape: :surface)
      none = frame_classes(shape: :none)

      assert_equal surface - classes(CardComponent::SHAPES[:surface]), none - classes(CardComponent::SHAPES[:none])
    end

    private

    def frame_classes(**)
      classes(render_inline(CardComponent.new(**)) { "Body" }.at_css("*")[:class])
    end

    def classes(string) = string.to_s.split
  end
end
