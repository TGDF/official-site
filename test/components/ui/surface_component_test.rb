# frozen_string_literal: true

require "test_helper"

module Ui
  class SurfaceComponentTest < ViewComponent::TestCase
    test "rests a raised card on the page, padded" do
      render_inline(SurfaceComponent.new) { "Body" }

      assert_equal look_classes(:surface, variant: :raised, shape: :surface, padding: :cluster), classes_of("div")
    end

    test "takes the shape and padding of its variant unless the caller names them" do
      render_inline(SurfaceComponent.new(variant: :muted)) { "Track" }
      assert_equal look_classes(:surface, variant: :muted, shape: :square, padding: :none), classes_of("div")

      render_inline(SurfaceComponent.new(variant: :muted, shape: :surface, padding: :related)) { "Track" }
      assert_equal look_classes(:surface, variant: :muted, shape: :surface, padding: :related), classes_of("div")
    end

    test "sets a highlight off the image behind it" do
      render_inline(SurfaceComponent.new(variant: :highlight, tag: :time)) { "5 Dec" }

      assert_equal look_classes(:surface, variant: :highlight), classes_of("time")
    end

    test "adds the caller's layout and refuses a look" do
      render_inline(SurfaceComponent.new(variant: :flat, tag: :aside, class: "flex min-w-0")) { "Sidebar" }
      assert_selector "aside.flex.min-w-0.bg-card", text: "Sidebar"

      assert_raises(DesignSystem::Registry::Error) { render_inline(SurfaceComponent.new(class: "p-6")) { "Body" } }
    end

    test "draws what the person may do with it" do
      render_inline(SurfaceComponent.new(variant: :raised, padding: :compact, interactions: %i[selectable draggable], tag: "agenda-session")) { "開幕" }

      assert_equal look_classes(:surface, variant: :raised, padding: :compact, interactions: %i[selectable draggable]), classes_of("agenda-session")
    end

    test "keeps its attributes" do
      render_inline(SurfaceComponent.new(variant: :outline, tag: "agenda-slot", data: { empty: true }, aria: { label: "11:00" })) { "11:00" }

      assert_selector "agenda-slot[data-empty][aria-label='11:00']", text: "11:00"
    end

    private

    def classes_of(selector) = page.find(selector, visible: :all)[:class].split.sort
    def look_classes(*, **) = DesignSystem.registry.look(*, **).split.sort
  end
end
