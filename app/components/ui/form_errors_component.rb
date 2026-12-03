# frozen_string_literal: true

module Ui
  # Lists a record's validation errors above its form.
  class FormErrorsComponent < ViewComponent::Base
    def initialize(record)
      super()
      @record = record
    end

    def render?
      @record.errors.any?
    end
  end
end
