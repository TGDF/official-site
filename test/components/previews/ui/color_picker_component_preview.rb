# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A colour for one attribute of an admin form, in the admin form's surface: the ui-sdk Color
  # Picker, a swatch opening a saturation and brightness square and a hue slider beside an input that
  # reads any CSS colour.
  #
  # - Level: Atom
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.color_field`), app/views/admin/options/_form.html.erb
  # @display theme admin
  class ColorPickerComponentPreview < ViewComponent::Preview
    # A year's brand colour, as the theme section starts it.
    # @param value text
    def default(value: "#fb2c36")
      render_with_template(template: "ui/form_component_preview/in_card",
                           locals: { component: Ui::ColorPickerComponent.new(object_name: :site, method: :theme_brand, value:) })
    end
  end
end
