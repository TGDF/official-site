# frozen_string_literal: true

module Ui
  # A table row; a disabled row, such as a deactivated record, is dimmed.
  class TableRowComponent < ViewComponent::Base
    def initialize(disabled: false)
      super()
      @disabled = disabled
    end

    def call
      tag.tr(content, class: "border-b border-border data-disabled:text-subtle-foreground", data: { disabled: @disabled || nil })
    end
  end
end
