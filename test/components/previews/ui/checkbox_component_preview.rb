# frozen_string_literal: true

module Ui
  # A checkbox for one boolean attribute of an admin form, drawn in the primary colour.
  #
  # - Level: Element
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.check_box_field`, the remove control of `f.image_field`), app/views/admin/agenda_times/_form.html.erb, app/views/admin/menu_items/_form.html.erb, app/views/admin/users/_form.html.erb and 6 more
  # @display theme admin
  class CheckboxComponentPreview < ViewComponent::Preview
    # A checkbox, unchecked or checked.
    # @param checked toggle
    def default(checked: false)
      render_with_template(template: "ui/form_component_preview/in_card",
                           locals: { component: Ui::CheckboxComponent.new(object_name: :agenda_time, method: :single, checked:) })
    end
  end
end
