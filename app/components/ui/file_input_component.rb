# frozen_string_literal: true

module Ui
  # A file input for one attribute. Its button is drawn like an outline button, in the destructive colour when invalid.
  class FileInputComponent < ViewComponent::Base
    BASE = "block w-full rounded-md text-sm text-muted-foreground #{States::FOCUS} #{States::DISABLED} #{States::INVALID} " \
            "file:mr-3 file:cursor-pointer file:rounded-md file:border file:border-input file:bg-card " \
            "file:px-4 file:py-2 file:text-sm file:font-medium file:text-muted-foreground hover:file:bg-accent " \
           "aria-invalid:file:border-destructive".freeze

    def initialize(object_name:, method:, **options)
      super()
      @object_name = object_name
      @method = method
      @options = options
    end

    def call
      file_field(@object_name, @method, @options.merge(class: class_names(BASE, @options[:class])))
    end
  end
end
