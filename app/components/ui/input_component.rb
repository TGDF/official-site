# frozen_string_literal: true

module Ui
  # A text-like control for one attribute: text, email, password, number, date, text area…
  # @tailwindcss/forms resets the native control; BASE is the box every text-like control and
  # select shares, so stacked fields line up. A mouse focus keeps the theme's ring colour.
  class InputComponent < ViewComponent::Base
    BASE = "w-full rounded-md border border-input py-2 text-sm focus:border-ring focus:ring-ring " \
           "focus-visible:border-transparent #{States::FOCUS} #{States::DISABLED} #{States::INVALID}".freeze
    PADDING = "px-3"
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
      public_send(@helper, @object_name, @method, @options.merge(class: class_names(BASE, PADDING, @options[:class])))
    end
  end
end
