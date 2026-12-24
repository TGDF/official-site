# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  #
  # A row of options of which one is checked, for a setting that changes the view, on ui-sdk Segmented
  # Control. The agenda editor picks its time scale with one, and the front its rooms. It changes how one
  # page is shown; a link to another page is a NavItem. Each option is a Segment, which only shows here.
  #
  # - Level: Molecule
  # - Kind: Forms
  # - Used in: app/components/agenda/editor_component.html.erb, app/components/agenda/day_component.html.erb
  class SegmentedControlComponentPreview < ViewComponent::Preview
    # The agenda editor's time scale with 15 minutes checked.
    # @param checked select { choices: [5, 10, 15, 30] }
    def default(checked: 15)
      render_with_template(locals: { checked: checked.to_i })
    end

    # The rooms a visitor filters a day's agenda by.
    # @display theme front
    # @param checked select [全部, 101AD, 101B, 101C]
    def front(checked: "101AD")
      render_with_template(locals: { checked: })
    end
  end
end
