# frozen_string_literal: true

module Ui
  # A file input for one attribute: the ui-sdk File Input, which opens the picker from its trigger
  # and submits the chosen file through the form once upgraded. The registry's `file_input` draws
  # the trigger as an md outline button, in the destructive colour when invalid; the chosen file's
  # name follows it.
  class FileInputComponent < ViewComponent::Base
    include LooksHelper

    def initialize(object_name:, method:, **options)
      super()
      @object_name = object_name
      @method = method
      @options = options
    end

    def call
      tag.ui_file_input(name: @options[:name] || field_name(@object_name, @method, multiple: @options[:multiple]),
                        **@options.slice(:accept, :multiple, :required, :disabled, :form), class: look(:file_input)) do
        safe_join([ trigger, files ])
      end
    end

    private

    def trigger
      html = @options.except(:name, :accept, :multiple, :required, :disabled, :form, :object)
      tag.ui_file_input_trigger do
        tag.button(type: "button", **html, id: html.fetch(:id) { field_id(@object_name, @method) },
                                   class: look(:file_input, :trigger, class: html[:class])) do
          safe_join([ render(Ui::IconComponent.new(name: "upload")), tag.span(I18n.t("helpers.select.prompt")) ])
        end
      end
    end

    def files
      tag.ui_file_input_list do
        tag.template { tag.ui_file_input_item { tag.span(class: look(:file_input, :file_name), data: { file: "name" }) } }
      end
    end
  end
end
