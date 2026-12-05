# frozen_string_literal: true

module Ui
  # A checkbox for one attribute, drawn by @tailwindcss/forms in the primary colour. Only a
  # keyboard focus shows the ring, as on every other control.
  class CheckboxComponent < ViewComponent::Base
    BASE = "size-4 rounded-control border-input text-primary focus:ring-0 focus:ring-offset-0 " \
            "focus-visible:ring-offset-2 #{States::FOCUS} #{States::DISABLED} #{States::INVALID}".freeze

    def initialize(object_name:, method:, checked_value: "1", unchecked_value: "0", **options)
      super()
      @object_name = object_name
      @method = method
      @checked_value = checked_value
      @unchecked_value = unchecked_value
      @options = options
    end

    def call
      check_box(@object_name, @method, @options.merge(class: class_names(BASE, @options[:class])),
                @checked_value, @unchecked_value)
    end
  end
end
