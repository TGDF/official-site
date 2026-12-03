# frozen_string_literal: true

module Ui
  # The submit and cancel buttons at the end of a form, under a rule; they wrap on a narrow screen.
  class FormActionsComponent < ViewComponent::Base
    def call
      tag.footer(content, class: "flex flex-wrap justify-end gap-3 border-t border-border pt-4")
    end
  end
end
