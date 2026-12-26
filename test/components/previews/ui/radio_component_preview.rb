# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # One of a few options of which one is chosen: the ui-sdk Radio, a dot in the primary colour when checked.
  #
  # - Level: Atom
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.collection_radio_buttons`)
  # @display max_width 400px
  class RadioComponentPreview < ViewComponent::Preview
    # Labelled radios in their group; the arrow keys move the choice.
    # @param disabled toggle
    def default(disabled: false)
      render_with_template(locals: { disabled: })
    end
  end
end
