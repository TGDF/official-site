# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  #
  # A row of options of which one is checked, for a setting that changes the view, on ui-sdk Segmented
  # Control. The agenda editor picks its time scale with one; the checked mark shows once the script loads.
  #
  # - Level: Molecule
  # - Kind: Forms
  # - Used in: app/components/agenda/editor_component.html.erb
  class SegmentedControlComponentPreview < ViewComponent::Preview
    # The agenda editor's time scale with 15 minutes checked.
    # @param checked select { choices: [5, 10, 15, 30] }
    def default(checked: 15)
      render_with_template(locals: { checked: checked.to_i })
    end

    # The time scale in the front theme, as a shared part shows in each theme.
    # @display theme front
    def front
      render_with_template(template: "ui/segmented_control_component_preview/default", locals: { checked: 15 })
    end
  end
end
