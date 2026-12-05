# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A row of options of which one is checked, for a setting that changes the view. The agenda editor
  # picks its time scale with one.
  #
  # - Level: Component
  # - Kind: Form controls
  # - Used in: app/components/agenda/editor_component.html.erb
  class SegmentedControlComponentPreview < ViewComponent::Preview
    # The agenda editor's time scale with 15 minutes checked.
    # @param checked select { choices: [5, 10, 15, 30] }
    def default(checked: 15)
      render_with_template(locals: { checked: checked.to_i })
    end
  end
end
