# frozen_string_literal: true

module Ui
  # @display theme admin
  class FieldComponentPreview < ViewComponent::Preview
    # @param hint text
    def default(hint: "Shown on the agenda")
      render_with_template(locals: { hint: })
    end
  end
end
