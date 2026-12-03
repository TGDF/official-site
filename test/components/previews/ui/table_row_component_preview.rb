# frozen_string_literal: true

module Ui
  # @display theme admin
  class TableRowComponentPreview < ViewComponent::Preview
    # @param disabled toggle
    def default(disabled: false)
      render_with_template(locals: { disabled: })
    end
  end
end
