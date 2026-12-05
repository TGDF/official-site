# frozen_string_literal: true

module Ui
  # Alias for callers not yet moved: a Field in its check layout, given a checkbox and its label.
  #
  # - Level: Molecule
  # - Kind: Forms
  # - Used in: app/form_builders/ui/form_builder.rb (each record of `f.collection_check_boxes`)
  # @display theme admin
  class CheckFieldComponentPreview < ViewComponent::Preview
    # A checkbox and its label, unchecked or checked.
    # @param checked toggle
    def default(checked: false)
      render_with_template(locals: { menu_item: MenuItem.new(visible: checked) })
    end
  end
end
