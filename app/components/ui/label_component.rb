# frozen_string_literal: true

module Ui
  # The label of a form control. Its frame places it: above the control in a Field, after the
  # checkbox in a CheckField.
  class LabelComponent < ViewComponent::Base
    BASE = "text-sm font-medium text-foreground"

    def initialize(object_name:, method:, text: nil, **options)
      super()
      @object_name = object_name
      @method = method
      @text = text
      @options = options
    end

    def call
      label(@object_name, @method, @text, @options.merge(class: class_names(BASE, @options[:class])))
    end
  end
end
