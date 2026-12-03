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

      assert_selector "form.inline-block[action='/rooms/1'] input[name=_method][value=delete]", visible: :all
      assert_selector "form button[data-turbo-confirm='Sure?']", text: "Delete"
    end

    test "hides its icon from assistive technology" do
      render_inline(ButtonComponent.new(icon: "edit", href: "/rooms/1/edit")) { "Edit" }

      assert_selector "a i.fa-edit[aria-hidden=true]", visible: :all
      assert_selector "a span", text: "Edit"
    end

    test "styles each variant from semantic tokens" do
      render_inline(ButtonComponent.new(variant: :ghost_destructive)) { "Delete" }

      assert_selector "button.text-destructive.hover\\:bg-destructive-muted"
    end
  end
end
