# frozen_string_literal: true

module Ui
  # @display theme admin
  class TableCellComponentPreview < ViewComponent::Preview
    # @param variant select { choices: [default, emphasis, muted] }
    def default(variant: :default)
      render_with_template(locals: { variant: variant.to_sym })
    end
  end
end
