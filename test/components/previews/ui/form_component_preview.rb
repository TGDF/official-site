# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # The form of one record, as an admin page places it on its surface: errors, the body of fields
  # and the actions under a rule, filled through Ui::FormBuilder.
  #
  # - Level: Organism
  # - Kind: Forms
  # - Used in: app/form_builders/ui/form_builder.rb (`f.body`, `f.actions`), app/views/admin/*/_form.html.erb, app/views/admin_users/sessions/new.html.erb
  # @display theme admin
  class FormComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A rejected form: errors above its fields, a hint, a checkbox field and the actions.
    def default
      menu_item = MenuItem.new
      menu_item.errors.add(:name, :blank)
      render_with_template(locals: { menu_item: })
    end

    # Ticket prices, in one column or in the columns the site options set them in.
    # @param columns select {{ Ui::FormComponent::BodyComponent::COLUMNS.keys }}
    def columns(columns: 1)
      render_with_template(locals: { columns: columns.to_i })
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
