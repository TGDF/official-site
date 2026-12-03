# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A button, or a link that looks like one; with a method it submits a form.
  #
  # - Level: Element
  # - Kind: Actions
  # - Used in: `app/components/news_list_item_component.html.erb`, `app/components/pass_component.html.erb`, `app/components/plan_component.html.erb`, `app/components/streaming_track_component.html.erb`, and 36 more
  class ButtonComponentPreview < ViewComponent::Preview
    # A `<button>` in the primary variant; the pill variant sits on the primary band.
    # @param variant select {{ Ui::ButtonComponent::VARIANTS.keys }}
    # @param text text
    def default(variant: :primary, text: "Save")
      render_with_template(locals: { variant: variant.to_sym, text: }, template: "ui/button_component_preview/button")
    end

    # A link styled as a button, such as a form's cancel.
    def link
      render(Ui::ButtonComponent.new(variant: :outline, href: "#")) { "Cancel" }
    end

    # A link with an icon before its label, as in a table row's actions.
    # @param icon text
    def with_icon(icon: "edit")
      render(Ui::ButtonComponent.new(variant: :ghost, icon:, href: "#")) { "Edit" }
    end

    # A form that submits with a method after a confirmation, as a row's delete.
    def with_method
      render(Ui::ButtonComponent.new(variant: :ghost_destructive, icon: "trash", href: "#", method: :delete, confirm: "Are you sure?")) { "Delete" }
    end

    # A button that cannot be pressed.
    def disabled
      render(Ui::ButtonComponent.new(disabled: true)) { "Save" }
    end

    # A pill link on the primary band, as on a ticket plan.
    # @display theme front
    def pill
      render_with_template(locals: { variant: :pill, text: "Buy now" }, template: "ui/button_component_preview/button")
    end
  end
end
