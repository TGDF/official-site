# frozen_string_literal: true

module Ui
  # A text-like control for one attribute: text, email, password, number, date, text area…
  class InputComponent < ViewComponent::Base
    STYLE = "w-full rounded-md border border-input px-3 py-2 text-sm focus:border-transparent focus:outline-none focus:ring-2 focus:ring-ring"
    HELPERS = %i[text_field email_field password_field date_field datetime_field datetime_local_field
                 time_field number_field url_field telephone_field text_area].freeze

    def initialize(object_name:, method:, as: :text_field, **options)
      super()
      @object_name = object_name
      @method = method
      @helper = HELPERS.include?(as) ? as : raise(ArgumentError, "unknown input #{as}")
      @options = options
    end

    def call
      public_send(@helper, @object_name, @method, @options.merge(class: class_names(STYLE, @options[:class])))
    end
  end
end
