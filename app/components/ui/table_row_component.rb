# frozen_string_literal: true

module Ui
  # A table row; a disabled row, such as a deactivated record, is dimmed.
  class TableRowComponent < ViewComponent::Base
    include LooksHelper

    def initialize(disabled: false)
      super()
      @disabled = disabled
    end

    def call
      tag.tr(content, class: look(:table_row), data: { disabled: @disabled || nil })
    end
  end
end
