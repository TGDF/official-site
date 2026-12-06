# frozen_string_literal: true

module Ui
  # A colour for one attribute: the ui-sdk Color Picker, a swatch that opens an OKLCH area and hue
  # slider beside a text input that reads any CSS colour. It edits and submits in OKLCH within the
  # P3 gamut, so a Tailwind palette value keeps its exact colour. A picker always holds a colour,
  # so `value:` is the one it starts from. Its parts are the registry's `color_picker` slots: the
  # input draws as an input, the popup as a floating card.
  class ColorPickerComponent < ViewComponent::Base
    include LooksHelper

    def initialize(object_name:, method:, value:, **html)
      super()
      @object_name = object_name
      @method = method
      @value = value
      @html = html
    end

    def call
      tag.ui_color_picker(name: field_name(@object_name, @method), "default-value": @value, space: "oklch", gamut: "p3",
                          data: @html[:data], class: look(:color_picker, :root, class: @html[:class])) do
        safe_join([ popover, input ])
      end
    end

    private

    def popover
      tag.ui_popover do
        safe_join([ trigger, content ])
      end
    end

    def trigger
      tag.ui_popover_trigger do
        tag.button(type: "button", "aria-label": t(".pick"), class: look(:color_picker, :trigger)) do
          tag.ui_color_picker_swatch(class: look(:color_picker, :swatch))
        end
      end
    end

    def content
      tag.ui_popover_content(align: "start", "side-offset": 8, class: look(:color_picker, :content)) do
        safe_join([ area, slider ])
      end
    end

    def area
      tag.ui_color_picker_area(class: look(:color_picker, :area)) do
        safe_join([ tag.ui_color_picker_area_canvas(class: look(:color_picker, :canvas)), tag.ui_color_picker_area_thumb(class: look(:color_picker, :thumb)) ])
      end
    end

    def slider
      tag.ui_color_picker_slider(channel: "hue", class: look(:color_picker, :slider)) do
        tag.ui_color_picker_slider_thumb(class: look(:color_picker, :thumb))
      end
    end

    def input
      tag.ui_color_picker_input(class: look(:color_picker, :value)) do
        tag.input(type: "text", id: @html.fetch(:id) { field_id(@object_name, @method) }, class: look(:input, kind: :line))
      end
    end
  end
end
