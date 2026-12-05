# frozen_string_literal: true

module Ui
  # A file input for one attribute: the ui-sdk File Input, which opens the picker from its trigger
  # and submits the chosen file through the form once upgraded. The trigger is drawn like an md
  # outline button, in the destructive colour when invalid; the chosen file's name follows it.
  class FileInputComponent < ViewComponent::Base
    BASE = "flex flex-wrap items-center gap-3"
    TRIGGER = "inline-flex h-9 cursor-pointer items-center gap-2 rounded-control border border-input bg-card px-4 " \
              "text-label text-muted-foreground transition-colors duration-base ease-base #{States::HOVER} " \
              "#{States::FOCUS} #{States::DISABLED} #{States::INVALID}".freeze
    FILE_NAME = "text-body text-muted-foreground"

    def initialize(object_name:, method:, **options)
      super()
      @object_name = object_name
      @method = method
      @options = options
    end

    def call
      tag.ui_file_input(name: @options[:name] || field_name(@object_name, @method, multiple: @options[:multiple]),
                        **@options.slice(:accept, :multiple, :required, :disabled, :form), class: BASE) do
        safe_join([ trigger, files ])
      end
    end

    private

    def trigger
      html = @options.except(:name, :accept, :multiple, :required, :disabled, :form, :object)
      tag.ui_file_input_trigger do
        tag.button(type: "button", **html, id: html.fetch(:id) { field_id(@object_name, @method) },
                                   class: class_names(TRIGGER, html[:class])) do
          safe_join([ render(Ui::IconComponent.new(name: "upload")), tag.span(I18n.t("helpers.select.prompt")) ])
        end
      end
    end

    def files
      tag.ui_file_input_list do
        tag.template { tag.ui_file_input_item { tag.span(class: FILE_NAME, data: { file: "name" }) } }
      end
    end
  end
end
