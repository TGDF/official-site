# frozen_string_literal: true

module Ui
  # Alias for callers not yet moved: a Field in its `:check` layout, given the checkbox and its
  # label together as content.
  class CheckFieldComponent < ViewComponent::Base
    def call
      render(Ui::FieldComponent.new(layout: :check)) { content }
    end
  end
end
