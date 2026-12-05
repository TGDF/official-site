# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # An image upload: the file input, then the attached image at its variant's size above its
  # remove control, one gap apart.
  #
  # - Level: Molecule
  # - Kind: Forms
  # - Used in: app/form_builders/ui/form_builder.rb (`f.image_field`), app/views/admin/speakers/_form.html.erb, app/views/admin/sliders/_form.html.erb, app/views/admin/sponsors/_form.html.erb and 3 more
  # @display theme admin
  class ImageFieldComponentPreview < ViewComponent::Preview
    include PreviewImages

    # An attached slide at its thumbnail size, with its remove checkbox.
    def default
      slider = with_image(Slider.new, :image)
      slider.build_image_attachment(blob: ActiveStorage::Blob.new(filename: "slide.jpg"))
      render_with_template(locals: { slider: })
    end

    # No image attached yet: only the file input.
    def empty
      render_with_template(template: "ui/image_field_component_preview/default", locals: { slider: Slider.new })
    end
  end
end
