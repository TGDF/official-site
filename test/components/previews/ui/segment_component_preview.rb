# frozen_string_literal: true

module Ui
  # @display theme admin
  # One option of a segmented control: the ui-sdk Segmented Control item, drawn checked from
  # data-checked. Shown in its ui-sdk root without the control's track, which the
  # SegmentedControl molecule draws.
  #
  # - Level: Atom
  # - Kind: Forms
  # - Used in: none yet; SegmentedControl (the agenda editor's time scale) is to render it
  class SegmentComponentPreview < ViewComponent::Preview
    # The agenda editor's time scale, one option checked.
    # @param checked select { choices: [5, 10, 15, 30] }
    def default(checked: 15)
      render_with_template(locals: { checked: checked.to_i })
    end

    # The same options in the front theme.
    # @display theme front
    def front
      render_with_template(template: "ui/segment_component_preview/default", locals: { checked: 15 })
    end
  end
end
