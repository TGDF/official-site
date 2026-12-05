# frozen_string_literal: true

module Ui
  # A text-like control for one attribute: text, email, password, number, date, time, text area…
  # A `type:` option reaches the native element, as with Rails' helpers.
  # @tailwindcss/forms resets the native control; BASE is the box every text-like control and
  # select shares, so stacked fields line up. A mouse focus keeps the theme's ring colour.
  class InputComponent < ViewComponent::Base
    BASE = "w-full rounded-control border border-input text-body focus:border-ring focus:ring-ring " \
           "focus-visible:border-transparent #{States::FOCUS} #{States::DISABLED} #{States::INVALID}".freeze
    PADDING = "px-3"
    # A one-line control is as tall as an md button; a text area grows with its rows.
    LINE = "h-9 py-1"
    AREA = "py-2"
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
      height = @helper == :text_area ? AREA : LINE
      public_send(@helper, @object_name, @method, @options.merge(class: class_names(BASE, PADDING, height, @options[:class])))
    end
  end
end
