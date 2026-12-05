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

    test "renders its icon through the icon element" do
      render_inline(ButtonComponent.new(icon: "edit", href: "/rooms/1/edit")) { "Edit" }

      assert_selector "a i.fa-edit.size-4[aria-hidden=true]", visible: :all
      assert_selector "a span", text: "Edit"
    end

    test "sizes itself to a control height instead of taking the width of its parent" do
      assert_equal %w[h-8 h-9 h-10 h-12], ButtonComponent::SIZES.values.map { it.split.first }
      render_inline(ButtonComponent.new(variant: :ghost, href: "/rooms/1/edit")) { "Edit" }

      assert_selector "a.inline-flex.text-label"
    end

    test "keeps the old sizes and shapes working as the new ones" do
      { { size: :inline, shape: :square } => { size: :md, shape: :control },
        { size: :lg, shape: :pill } => { size: :lg, shape: :full },
        { shape: :rounded } => { shape: :control } }.each do |old, new|
        assert_equal classes_for(**new), classes_for(**old)
      end
      assert_equal (classes_for(size: :lg) + %w[w-full]).sort, classes_for(size: :block)
    end

    test "every look takes keyboard focus" do
      ButtonComponent::VARIANTS.each_key do |variant|
        render_inline(ButtonComponent.new(variant:, href: "/")) { "Go" }

        assert_selector "a.focus-visible\\:ring-2"
      end
    end

    test "changing one axis leaves the other axes' classes alone" do
      axes = { variant: ButtonComponent::VARIANTS, size: ButtonComponent::SIZES, shape: ButtonComponent::SHAPES }
      axes.each do |axis, values|
        one, other = values.keys.first(2)

        assert_equal classes_for(axis => one) - classes_of(values[one]), classes_for(axis => other) - classes_of(values[other]),
                     "#{axis} changed more than its own classes"
      end
    end

    private

    def classes_for(**axes)
      render_inline(ButtonComponent.new(**axes)) { "Go" }
      classes_of(page.find("button")[:class])
    end

    def classes_of(string)
      string.to_s.split.sort
    end
  end
end
