# frozen_string_literal: true

module Ui
  # Builds admin forms from the design system: each control gets its look here, and
  # fields, errors and actions render their components (docs/design-system.md#forms).
  class FormBuilder < ActionView::Helpers::FormBuilder
    CONTROL = "w-full rounded-md border border-input px-3 py-2 text-sm focus:border-transparent focus:outline-none focus:ring-2 focus:ring-ring"
    LABEL = "text-sm font-medium text-foreground"
    INLINE_LABEL = "ml-2 block text-sm font-medium text-foreground"
    CHECK_BOX = "h-4 w-4 rounded border border-input text-primary focus:ring-2 focus:ring-ring"
    FILE = "mt-1 block w-full text-sm text-foreground"
    TEXT_FIELDS = %i[text_field email_field password_field date_field datetime_field datetime_local_field
                     time_field number_field url_field telephone_field text_area].freeze

    TEXT_FIELDS.each do |helper|
      define_method(helper) do |method, options = {}|
        super(method, styled(options, CONTROL))
      end
    end

    def label(method, text = nil, options = {}, &)
      text, options = nil, text if text.is_a?(Hash)
      inline = options.delete(:inline)
      super(method, text, styled(options, inline ? INLINE_LABEL : LABEL), &)
    end

    def select(method, choices = nil, options = {}, html_options = {}, &)
      super(method, choices, options, styled(html_options, CONTROL), &)
    end

    def collection_select(method, collection, value_method, text_method, options = {}, html_options = {})
      super(method, collection, value_method, text_method, options, styled(html_options, CONTROL))
    end

    def check_box(method, options = {}, checked_value = "1", unchecked_value = "0")
      super(method, styled(options, CHECK_BOX), checked_value, unchecked_value)
    end

    def file_field(method, options = {})
      super(method, styled(options, FILE))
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

    def styled(options, classes)
      options.merge(class: @template.class_names(classes, options[:class]))
    end
  end
end
