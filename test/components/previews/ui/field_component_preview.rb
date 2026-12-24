# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # A form field: the ui-sdk Field around its label, the control, an optional hint and the server's
  # errors, one gap apart. A checkbox's field puts the control before its label on one row.
  #
  # - Level: Molecule
  # - Kind: Forms
  # - Used in: app/form_builders/ui/form_builder.rb (`f.field`, `f.check_box_field`), app/views/admin/rooms/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin_users/sessions/new.html.erb and 18 more
  class FieldComponentPreview < ViewComponent::Preview
    # A field with a hint under its control, or a checkbox before its label.
    # @param hint text
    # @param orientation select {{ Ui::FieldComponent::ORIENTATIONS.keys }}
    def default(hint: "顯示於議程表", orientation: :vertical)
      render_with_template(locals: { record: orientation.to_sym == :horizontal ? MenuItem.new : Room.new, hint:, orientation: orientation.to_sym })
    end

    # A field with only its label and control.
    def without_hint
      render_with_template(template: "ui/field_component_preview/default", locals: { record: Room.new, hint: nil, orientation: :vertical })
    end

    # A field whose attribute failed validation: its control is marked invalid and the error shows under it.
    def invalid
      render_with_template(template: "ui/field_component_preview/default",
                           locals: { record: Room.new.tap(&:validate), hint: nil, orientation: :vertical })
    end
  end
end
