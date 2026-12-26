# frozen_string_literal: true

require "test_helper"

module Ui
  class SurfaceComponentTest < ViewComponent::TestCase
    test "rests on the page as an edged panel, unpadded unless the caller pads it" do
      render_inline(SurfaceComponent.new) { "Body" }
      assert_equal look_classes(:surface, variant: :outline, padding: :none), classes_of("div")

      render_inline(SurfaceComponent.new(variant: :muted, padding: :sm)) { "Track" }
      assert_equal look_classes(:surface, variant: :muted, padding: :sm), classes_of("div")
    end

    test "adds the caller's layout and refuses a look" do
      render_inline(SurfaceComponent.new(tag: :aside, class: "flex min-w-0")) { "Sidebar" }
      assert_selector "aside.flex.min-w-0.bg-background", text: "Sidebar"

      assert_raises(DesignSystem::Registry::Error) { render_inline(SurfaceComponent.new(class: "p-6")) { "Body" } }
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
