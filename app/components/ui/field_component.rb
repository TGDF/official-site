# frozen_string_literal: true

module Ui
  # A form field: its label, the control as content, and an optional hint, one gap apart.
  class FieldComponent < ViewComponent::Base
    def initialize(label:, hint: nil)
      super()
      @label = label
      @hint = hint
    end

    def call
      tag.div(class: "flex min-w-0 flex-col gap-2") do
        safe_join([ @label, content, (render(Ui::HintComponent.new) { @hint } if @hint) ].compact)
      end
    end
  end
end
