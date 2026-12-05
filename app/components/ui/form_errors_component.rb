# frozen_string_literal: true

module Ui
  # Lists a record's validation errors above its form, in the destructive alert's list.
  class FormErrorsComponent < ViewComponent::Base
    include LooksHelper

    def initialize(record)
      super()
      @record = record
    end

    def render?
      @record.errors.any?
    end
  end
end
