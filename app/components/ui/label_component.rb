# frozen_string_literal: true

module Ui
  # The label of a form control: above it, or inline after a checkbox.
  class LabelComponent < ViewComponent::Base
    STYLES = {
      stacked: "text-sm font-medium text-foreground",
      inline: "ml-2 block text-sm font-medium text-foreground"
    }.freeze

    def initialize(object_name:, method:, text: nil, placement: :stacked, **options)
      super()
      @object_name = object_name
      @method = method
      @text = text
      @placement = placement
      @options = options
    end

    def call
      label(@object_name, @method, @text, @options.merge(class: class_names(STYLES.fetch(@placement), @options[:class])))
    end
  end
end
