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

      assert_selector "form.flex.flex-col.gap-cluster[action='/tags'] > div.grid ui-field input[name='tag[name]']"
      assert_selector "form > footer button[type=submit]"
    end

    test "keeps the layout the page gives the form" do
      render_in_view_context { render(Ui::FormComponent.new(model: Tag.new, url: "/tags", html: { id: "tag", class: "w-full" })) { "" } }

      assert_selector "form#tag.gap-cluster.w-full"
    end

    test "spaces the fields with one gap" do
      render_inline(FormComponent::BodyComponent.new) { "Fields" }

      assert_selector "div.grid.grid-cols-1", text: "Fields"
      assert_empty DesignSystem.registry.look(:form, :body).split - page.find("div")[:class].split
    end

    test "changes only the columns between column counts" do
      classes = FormComponent::BodyComponent::COLUMNS.to_h do |columns, own|
        render_inline(FormComponent::BodyComponent.new(columns:)) { "Fields" }
        [ columns, page.find("div")[:class].split - own.to_s.split ]
      end

      assert_equal [ DesignSystem.registry.look(:form, :body).split ], classes.values.uniq
    end

    test "draws the rule above the actions with a separator" do
      render_inline(FormComponent::ActionsComponent.new) { "Save" }

      assert_selector "footer.flex-col > hr + div.flex-wrap.justify-end", text: "Save"
    end
  end
end
