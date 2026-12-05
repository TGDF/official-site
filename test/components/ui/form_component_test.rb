# frozen_string_literal: true

require "test_helper"

module Ui
  class FormComponentTest < ViewComponent::TestCase
    test "fills the form through the design system's builder, one rhythm apart" do
      render_in_view_context do
        render(Ui::FormComponent.new(model: Tag.new, url: "/tags")) do |f|
          f.body { f.field(:name) { f.text_field :name } } + f.actions { f.submit }
        end
      end

      assert_selector "form.flex.flex-col.gap-6[action='/tags'] > div.grid ui-field input[name='tag[name]']"
      assert_selector "form > footer button[type=submit]"
    end

    test "keeps the classes the page gives the form" do
      render_in_view_context { render(Ui::FormComponent.new(model: Tag.new, url: "/tags", html: { id: "tag" })) { "" } }

      assert_selector "form#tag.gap-6"
    end

    test "spaces the fields with one gap" do
      render_inline(FormComponent::BodyComponent.new) { "Fields" }

      assert_selector "div.grid.gap-y-4", text: "Fields"
    end

    test "changes only the columns between column counts" do
      classes = FormComponent::BodyComponent::COLUMNS.to_h do |columns, own|
        render_inline(FormComponent::BodyComponent.new(columns:)) { "Fields" }
        [ columns, page.find("div")[:class].split - own.to_s.split ]
      end

      assert_equal [ FormComponent::BodyComponent::BASE.split ], classes.values.uniq
    end

    test "draws the rule above the actions with a separator" do
      render_inline(FormComponent::ActionsComponent.new) { "Save" }

      assert_selector "footer > hr + div", text: "Save"
    end

    test "keeps the old part names working" do
      render_inline(FormBodyComponent.new(columns: 2)) { "Fields" }

      assert_selector "div.md\\:grid-cols-2", text: "Fields"

      render_inline(FormActionsComponent.new) { "Save" }

      assert_selector "footer hr"
    end
  end
end
