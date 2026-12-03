# frozen_string_literal: true

module Ui
  # A checkbox and its label on one line, one gap apart.
  class CheckFieldComponent < ViewComponent::Base
    def call
      tag.div(content, class: "flex items-center gap-2")
    end
  end
end
