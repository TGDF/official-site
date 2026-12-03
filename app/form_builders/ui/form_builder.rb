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

    def label(method, text = nil, options = {})
      text, options = nil, text if text.is_a?(Hash)
      placement = options.delete(:inline) ? :inline : :stacked
      @template.render(Ui::LabelComponent.new(object_name: @object_name, method:, text:, placement:,
                                              **objectify_options(options)))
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
                                                 **objectify_options(options)))
    end

    def file_field(method, options = {})
      self.multipart = true
      @template.render(Ui::FileInputComponent.new(object_name: @object_name, method:, **objectify_options(options)))
    end

    def submit(value = nil, options = {})
      value, options = nil, value if value.is_a?(Hash)
      @template.render(Ui::ButtonComponent.new(type: "submit", name: "commit", **options)) { value || submit_default_value }
    end

    # A labelled control: `f.field(:title) { f.text_field :title }`. `label:` replaces the
    # attribute's name, such as an association's name for its foreign key.
    def field(method, label: nil, hint: nil, &)
      @template.render(Ui::FieldComponent.new(label: self.label(method, label), hint:), &)
    end

    # A checkbox followed by its label.
    def check_box_field(method, **options)
      @template.render(Ui::CheckFieldComponent.new) { check_box(method, options) + label(method, inline: true) }
    end

    # A file input for an image, with the attached image and its remove checkbox.
    def image_field(method, variant: nil)
      url = attached_image_url(method, variant)
      @template.render(Ui::ImageFieldComponent.new(url:)) do |field|
        field.with_remove { check_box_field(:"remove_#{method}") } if url && object.respond_to?(:"remove_#{method}")
        file_field(method)
      end
    end

    def errors
      @template.render(Ui::FormErrorsComponent.new(object))
    end

    def actions(&)
      @template.render(Ui::FormActionsComponent.new, &)
    end

    private

    def attached_image_url(method, variant)
      return unless object.public_send(method).attached?

      variant ? object.public_send(:"#{method}_url", variant) : object.public_send(:"#{method}_url")
    end
  end
end
