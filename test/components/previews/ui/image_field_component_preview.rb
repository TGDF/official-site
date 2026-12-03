# frozen_string_literal: true

module Ui
  # An image upload: the file input, then the attached image above its remove control.
  #
  # - Level: Component
  # - Kind: Forms
  # - Used in: app/form_builders/ui/form_builder.rb (`f.image_field`), app/views/admin/speakers/_form.html.erb, app/views/admin/sliders/_form.html.erb, app/views/admin/sponsors/_form.html.erb and 3 more
  # @display theme admin
  class ImageFieldComponentPreview < ViewComponent::Preview
    include PreviewImages

    # An attached image with its remove checkbox.
    def default
      render_with_template(locals: { url: with_image(Slider.new, :image).image_url(:thumb) })
    end

    # No image attached yet: only the file input.
    def empty
      render_with_template(template: "ui/image_field_component_preview/default", locals: { url: nil })
    end
  end
end
