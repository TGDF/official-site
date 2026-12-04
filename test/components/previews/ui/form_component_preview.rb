# frozen_string_literal: true

module Ui
  # An admin form as Ui::FormBuilder lays it out in its card: errors, the body of fields and the actions.
  #
  # - Level: none (Ui::FormBuilder composes the form Elements; there is no form component)
  # - Kind: Forms
  # - Used in: app/controllers/admin/base_controller.rb (default form builder), app/views/admin/slots/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin_users/sessions/new.html.erb and 18 more
  # @display theme admin
  class FormComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A rejected form: errors above its fields, a hint, a checkbox field and the actions.
    def default
      menu_item = MenuItem.new
      menu_item.errors.add(:name, :blank)
      render_with_template(locals: { menu_item: })
    end

    # An image field with an attached image and its remove checkbox.
    def image_field
      slider = with_image(Slider.new, :image)
      slider.build_image_attachment(blob: ActiveStorage::Blob.new(filename: "slide.jpg"))
      render_with_template(locals: { slider: })
    end

    # An image field with no image attached: only the file input.
    def empty_image_field
      render_with_template(template: "ui/form_component_preview/image_field", locals: { slider: Slider.new })
    end
  end
end
