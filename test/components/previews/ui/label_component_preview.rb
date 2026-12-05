# frozen_string_literal: true

module Ui
  # The label of a form control. It has no margin: a Field puts it above its control, or
  # after its checkbox in the check layout.
  #
  # - Level: Atom
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.field`, `f.check_box_field`), app/views/admin/rooms/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin_users/sessions/new.html.erb and 18 more
  # @display theme admin
  class LabelComponentPreview < ViewComponent::Preview
    # A label with given text.
    # @param text text
    def default(text: "場地名稱")
      in_card(Ui::LabelComponent.new(object_name: :room, method: :name, text:))
    end

    # A label without text, named from the attribute's translation.
    def from_attribute
      in_card(Ui::LabelComponent.new(object_name: :room, method: :name, object: Room.new))
    end

    # The same label in the front theme.
    # @display theme front
    def front
      in_card(Ui::LabelComponent.new(object_name: :room, method: :name, text: "場地名稱"))
    end

    private

    def in_card(component)
      render_with_template(template: "ui/form_component_preview/in_card", locals: { component: })
    end
  end
end
