# frozen_string_literal: true

module Ui
  # A checkbox and its label on one line.
  class CheckFieldComponent < ViewComponent::Base
    def call
      tag.div(content, class: "flex items-center")
    end
  end
end
