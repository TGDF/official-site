# frozen_string_literal: true

module Ui
  # A form field: its label, the control, and an optional hint, stacked.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/form_builders/ui/form_builder.rb (`f.field`), app/views/admin/rooms/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin_users/sessions/new.html.erb and 18 more
  # @display theme admin
  class FieldComponentPreview < ViewComponent::Preview
    # A field with a hint under its control.
    # @param hint text
    def default(hint: "Shown on the agenda")
      render_with_template(locals: { hint: })
    end

    # A field with only its label and control.
    def without_hint
      render_with_template(template: "ui/field_component_preview/default", locals: { hint: nil })
    end
  end
end
