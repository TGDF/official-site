# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  # One tab of a Tabs: a link to another view of the same page, its selected state marked by a
  # two-pixel primary rule from data-selected. Shown without the Tabs list and its rule.
  #
  # - Level: Atom
  # - Kind: Navigation
  # - Used in: app/components/ui/tabs_component.rb
  class TabComponentPreview < ViewComponent::Preview
    # The agenda's days, one selected.
    # @param selected select { choices: [1, 2, 3] }
    def default(selected: 2)
      render_with_template(locals: { selected: selected.to_i })
    end

    # The same days in the front theme.
    # @display theme front
    def front
      render_with_template(template: "ui/tab_component_preview/default", locals: { selected: 1 })
    end
  end
end
