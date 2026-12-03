# frozen_string_literal: true

module Ui
  # A file input for one attribute.
  class FileInputComponent < ViewComponent::Base
    STYLE = "mt-1 block w-full text-sm text-foreground"

    def initialize(object_name:, method:, **options)
      super()
      @object_name = object_name
      @method = method
      @options = options
    end

    def call
      file_field(@object_name, @method, @options.merge(class: class_names(STYLE, @options[:class])))
    end
  end
end
