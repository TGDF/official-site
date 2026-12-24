# frozen_string_literal: true

require "test_helper"

module Ui
  class ButtonComponentTest < ViewComponent::TestCase
    test "renders a button without a destination" do
      render_inline(ButtonComponent.new(type: "submit")) { "Save" }

      assert_selector "button[type=submit]", text: "Save"
    end

    test "renders a link to a destination" do
      render_inline(ButtonComponent.new(variant: :outline, href: "/rooms")) { "Cancel" }

      assert_selector "a[href='/rooms']", text: "Cancel"
    end

    test "submits a method through a form that asks to confirm" do
      render_inline(ButtonComponent.new(href: "/rooms/1", method: :delete, confirm: "Sure?")) { "Delete" }

      assert_selector "form[action='/rooms/1'] input[name=_method][value=delete]", visible: :all
      assert_equal look(:button, :form), page.find("form")[:class]
      assert_selector "form button[data-turbo-confirm='Sure?']", text: "Delete"
    end

    test "renders an icon alone, so nothing beside it moves it off centre" do
      render_inline(ButtonComponent.new(icon: "bars", aria: { label: "Menu" }))

      assert_selector "button[aria-label=Menu] > i.fa-bars:only-child", visible: :all
    end

    test "renders its icon before its label" do
      render_inline(ButtonComponent.new(icon: "edit", href: "/rooms/1/edit")) { "Edit" }

      assert_selector "a i.fa-edit[aria-hidden=true]", visible: :all
      assert_selector "a span", text: "Edit"
    end

    test "draws the registry's button for its axes" do
      render_inline(ButtonComponent.new(variant: :ghost, size: :sm, href: "/")) { "Go" }

      assert_equal look(:button, variant: :ghost, size: :sm), page.find("a")[:class]
    end

    test "defaults to a primary md control" do
      render_inline(ButtonComponent.new) { "Go" }

      assert_selector "button.bg-primary.h-control-md.rounded-md.text-body-sm.font-semibold"
    end

    test "the front's call to action takes the surrounding type" do
      render_inline(ButtonComponent.new(size: :xl, href: "/")) { "Buy" }

      assert_selector "a.inline-block.rounded-md:not(.text-body-sm)"
    end

    test "takes layout from its caller and refuses a look" do
      render_inline(ButtonComponent.new(size: :lg, class: "w-full")) { "Sign in" }

      assert_selector "button.w-full.h-control-lg"
      assert_raises(DesignSystem::Registry::Error) { render_inline(ButtonComponent.new(class: "text-primary")) { "Go" } }
    end

    test "refuses an undeclared value" do
      assert_raises(DesignSystem::Look::Error) { render_inline(ButtonComponent.new(variant: :inverse)) { "Go" } }
    end

    private

    def look(...) = DesignSystem.registry.look(...)
  end
end
