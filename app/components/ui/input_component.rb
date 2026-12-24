# frozen_string_literal: true

module Ui
  # A text-like control for one attribute: text, email, password, number, date, time…
  # A `type:` option reaches the native element, as with Rails' helpers.
  # @tailwindcss/forms resets the native control; the registry's `input` is the box every
  # text-like control and the select trigger share, so stacked fields line up; it is as tall as an md button.
  class InputComponent < ViewComponent::Base
    include LooksHelper

    HELPERS = %i[text_field email_field password_field date_field datetime_field datetime_local_field
                 time_field number_field url_field telephone_field].freeze

    def initialize(object_name:, method:, as: :text_field, **options)
      super()
      @object_name = object_name
      @method = method
      @helper = HELPERS.include?(as) ? as : raise(ArgumentError, "unknown input #{as}")
      @options = options
    end

    def call
      public_send(@helper, @object_name, @method, @options.merge(class: look(:input, class: @options[:class])))
    end
  end
end
