# frozen_string_literal: true

module Ui
  # @display theme front
  class OutlineCardComponentPreview < ViewComponent::Preview
    # @param centered toggle
    def default(centered: true)
      render_with_template(locals: { centered: })
    end
  end
end
