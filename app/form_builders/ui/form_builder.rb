# frozen_string_literal: true

module Ui
  # Builds admin forms from the design system: each control, field, error list and
  # action row renders its component (docs/design-system.md#forms).
  class FormBuilder < ActionView::Helpers::FormBuilder
    Ui::InputComponent::HELPERS.each do |helper|
      define_method(helper) do |method, options = {}|
        @template.render(Ui::InputComponent.new(object_name: @object_name, method:, as: helper, **objectify_options(options)))
      end
    end

    # A field's label is text at the label role, in the page's own colour.
    def label(method, text = nil, options = {}, &)
      text, options = nil, text if text.is_a?(Hash)
      super(method, text, options.merge(class: @template.look(:text, size: :sm, weight: :strong, tone: :inherit, class: options[:class])), &)
    end

    def select(method, choices = nil, options = {}, html_options = {})
      @template.render(Ui::SelectComponent.new(object_name: @object_name, method:, choices:,
                                               options: objectify_options(options),
                                               **@default_html_options.merge(html_options)))
    end

    def collection_select(method, collection, value_method, text_method, options = {}, html_options = {})
      @template.render(Ui::SelectComponent.new(object_name: @object_name, method:, collection:, value_method:, text_method:,
                                               options: objectify_options(options),
                                               **@default_html_options.merge(html_options)))
    end

    def check_box(method, options = {}, checked_value = "1", unchecked_value = "0")
      @template.render(Ui::CheckboxComponent.new(object_name: @object_name, method:, checked_value:, unchecked_value:,
                                                 **element_options(options)))
    end

    # A checkbox and label per record in a ui-sdk Checkbox Group, which sends the checked values as
    # `method[]`.
    def collection_check_boxes(method, collection, value_method, text_method, options = {}, _html_options = {})
      checked = Array(options[:checked]).map(&:to_s)
      boxes = collection.map do |item|
        value = item.public_send(value_method)
        check_box_item(method, value, item.public_send(text_method), checked.include?(value.to_s))
      end

      @template.tag.ui_checkbox_group(@template.safe_join(boxes), name: field_name(method, multiple: true),
                                                                  "default-value": checked.join(",").presence,
                                                                  class: @template.look(:stack, gap: 2))
    end

    # A radio and label per option in a ui-sdk Radio Group, which sends the checked value as `method`: the
    # attribute's own, or `checked`. The options stand in a row, unless `class:` lays them out, with
    # `item_classes` placing an option by its value.
    def collection_radio_buttons(method, collection, value_method, text_method, options = {}, html_options = {})
      checked = options.fetch(:checked) { object&.public_send(method) }.to_s
      item_classes = options.fetch(:item_classes, {})
      radios = collection.map do |item|
        value = item.public_send(value_method)
        radio_item(value.to_s, item.public_send(text_method), checked, class: item_classes[value])
      end

      @template.tag.ui_radio_group(@template.safe_join(radios), **html_options, name: field_name(method), "default-value": checked.presence,
                                                                class: html_options[:class] || @template.look(:row, gap: 8, wrap: true))
    end

    # A colour picker starting from the attribute's colour, else `default`: a picker always holds one.
    def color_field(method, default:, **options)
      @template.render(Ui::ColorPickerComponent.new(object_name: @object_name, method:,
                                                    value: object.public_send(method).presence || default, **options))
    end

    def file_field(method, options = {})
      self.multipart = true
      @template.render(Ui::FileInputComponent.new(object_name: @object_name, method:, **element_options(options)))
    end

    def submit(value = nil, options = {})
      value, options = nil, value if value.is_a?(Hash)
      @template.render(Ui::ButtonComponent.new(type: "submit", name: "commit", **options)) { value || submit_default_value }
    end

    # A labelled control: `f.field(:title) { f.text_field :title }`. `label:` replaces the
    # attribute's name, such as an association's name for its foreign key.
    # The attribute's errors show under the control and mark it invalid. An image's hint is the size to upload,
    # unless `hint:` says something else.
    def field(method, label: nil, hint: image_size_hint(method), &)
      @template.render(Ui::FieldComponent.new(label: self.label(method, label), hint:, errors: errors_on(method)), &)
    end

    # A checkbox followed by its label.
    def check_box_field(method, **options)
      @template.render(Ui::FieldComponent.new(label: label(method), errors: errors_on(method), orientation: :horizontal)) { check_box(method, options) }
    end

    # A file input for an image, with the attached image at `variant` and its remove checkbox.
    def image_field(method, variant:)
      @template.render(Ui::ImageFieldComponent.new(record: object, field: method, variant:)) do |field|
        field.with_remove { check_box_field(:"remove_#{method}") } if object.respond_to?(:"remove_#{method}")
        file_field(method)
      end
    end

    # The size to upload an image at, the largest the site shows it, and what becomes of another ratio. `variant`
    # names the one to ask for where the largest depends on the record's year. Nothing for any other attribute.
    def image_size_hint(method, variant = nil)
      variants = object.class.try(:reflect_on_attachment, method)&.named_variants
      return if variants.blank?

      crops = variants.values.map { |named| named.transformations.first }
      crop, (width, height) = variant ? variants.fetch(variant).transformations.first : crops.max_by { |_, (w, h)| w * h }
      I18n.t(crop, scope: "helpers.image_size", width:, height:)
    end

    # The Form's body, its fields one rhythm apart: `f.body { f.field(:title) { … } }`.
    def body(columns: 1, &)
      @template.render(Ui::FormComponent::BodyComponent.new(columns:), &)
    end

    # A page's fields on panels, what is set once beside the rest:
    # `f.panels { |panels| panels.with_aside { f.field(:order) { … } } … }`.
    def panels(&)
      @template.render(Ui::FormComponent::PanelsComponent.new, &)
    end

    def errors
      @template.render(Ui::FormErrorsComponent.new(object))
    end

    # The Form's actions, under a rule, or with `bar:` on a panel at the foot of the screen.
    def actions(bar: false, &)
      @template.render(Ui::FormComponent::ActionsComponent.new(bar:), &)
    end

    private

    # The builder's options a ui-sdk element takes; the rest only steer Rails' own tag helpers.
    def element_options(options)
      objectify_options(options).except(:skip_default_ids, :allow_method_names_outside_object)
    end

    def errors_on(method)
      object.respond_to?(:errors) ? object.errors[method] : []
    end

    # An option's radio and text in one label, the text strong while the radio is checked.
    def radio_item(value, text, checked, **html)
      radio = @template.render(Ui::RadioComponent.new(value:, checked: value == checked))
      @template.tag.label(radio + @template.tag.span(text, class: @template.look(:radio, :label)),
                          class: @template.look(:row, gap: 2, align: :center, class: html[:class]))
    end

    # A record's checkbox and label in the group, which names it.
    def check_box_item(method, value, text, checked)
      id = field_id(method, value)
      box = check_box(method, { id:, checked:, multiple: true, group: true }, value, nil)
      @template.render(Ui::FieldComponent.new(orientation: :horizontal)) { box + label(method, text, for: id) }
    end
  end
end
