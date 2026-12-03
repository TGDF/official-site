# frozen_string_literal: true

module Ui
  # The buttons acting on one table row.
  class RowActionsComponent < ViewComponent::Base
    def call
      tag.div(content, class: "flex items-center gap-2.5")
    end
  end
end
