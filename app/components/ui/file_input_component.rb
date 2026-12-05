# frozen_string_literal: true

module Ui
  # A file input for one attribute. Its button is drawn like an md outline button, in the
  # destructive colour when invalid; the chosen file's name follows it in muted body text.
  class FileInputComponent < ViewComponent::Base
    BASE = "block w-full rounded-control text-body text-muted-foreground #{States::FOCUS} #{States::DISABLED} #{States::INVALID} " \
           "file:mr-3 file:h-9 file:cursor-pointer file:rounded-control file:border file:border-input file:bg-card " \
           "file:px-4 file:text-label file:text-muted-foreground file:transition-colors file:duration-base file:ease-base " \
           "hover:file:bg-accent hover:file:text-accent-foreground aria-invalid:file:border-destructive".freeze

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
