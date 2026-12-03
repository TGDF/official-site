# frozen_string_literal: true

module Ui
  # A checkbox for one attribute.
  class CheckboxComponent < ViewComponent::Base
    STYLE = "h-4 w-4 rounded border border-input text-primary #{States::FOCUS} #{States::INVALID}"

    def initialize(object_name:, method:, checked_value: "1", unchecked_value: "0", **options)
      super()
      @object_name = object_name
      @method = method
      @checked_value = checked_value
      @unchecked_value = unchecked_value
      @options = options
    end

    def call
      check_box(@object_name, @method, @options.merge(class: class_names(STYLE, @options[:class])),
                @checked_value, @unchecked_value)
    end
  end
end
