# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A text-like control for one attribute of an admin form, in the admin form's surface.
  #
  # - Level: Atom
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.text_field` and the other input helpers), app/views/admin/rooms/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin_users/sessions/new.html.erb and 17 more
  # @display theme admin
  class InputComponentPreview < ViewComponent::Preview
    # An empty control of the chosen helper, showing its placeholder; an invalid one has a
    # destructive border, as after a rejected save.
    # @param as select [text_field, email_field, password_field, number_field, url_field, date_field]
    # @param placeholder text
    # @param invalid toggle
    def default(as: :text_field, placeholder: "例如：第一會議室", invalid: false)
      in_card(Ui::InputComponent.new(object_name: :room, method: :name, as: as.to_sym, placeholder:,
                                     aria: { invalid: invalid.presence }))
    end

    # A control holding the record's current value, as an edit form shows it.
    def with_value
      in_card(Ui::InputComponent.new(object_name: :room, method: :name, object: Room.new(name: "第一會議室")))
    end

    # The same control in the front theme, where body text is larger.
    # @display theme front
    # @param as select [text_field, email_field, password_field, number_field, url_field, date_field, time_field, text_area]
    def front(as: :text_field)
      in_card(Ui::InputComponent.new(object_name: :room, method: :name, as: as.to_sym, placeholder: "例如：第一會議室"))
    end

    private

    def in_card(component)
      render_with_template(template: "ui/form_component_preview/in_card", locals: { component: })
    end
  end
end
