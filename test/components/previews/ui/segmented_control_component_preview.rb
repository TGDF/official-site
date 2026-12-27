# frozen_string_literal: true

module Ui
  # @logical_path molecules
  #
  # A row of options of which one is checked, for a setting that changes the view, on ui-sdk Segmented
  # Control. The agenda editor picks its time scale with one, and the agenda its rooms. It changes how one
  # page is shown; a link to another page is a NavItem. Each option is a Segment, which only shows here.
  #
  # - Level: Molecule
  # - Kind: Forms
  # - Used in: app/components/agenda/editor_component.html.erb, app/components/agenda/day_component.html.erb
  class SegmentedControlComponentPreview < ViewComponent::Preview
    # The agenda editor's time scale with 15 minutes checked; `primary` is the front's, filled in the year's dark colour.
    # @param tone select {{ DesignSystem.registry.values(:segment, :tone) }}
    def default(tone: :default)
      render_with_template(locals: { checked: 15, tone: tone.to_sym })
    end
  end
end
