# frozen_string_literal: true

module Ui
  # Help text under a form control, in the Field that places it.
  #
  # - Level: Atom
  # - Kind: Form controls
  # - Used in: app/components/ui/field_component.rb (`f.field(hint:)`)
  # @display theme admin
  class HintComponentPreview < ViewComponent::Preview
    # A hint under its control, as under a slot's title.
    # @param text text
    def default(text: "沒有議程時顯示，例如「午休」")
      render_with_template(locals: { text: })
    end

    # The same hint in the front theme.
    # @display theme front
    # @param text text
    def front(text: "沒有議程時顯示，例如「午休」")
      render_with_template(template: "ui/hint_component_preview/default", locals: { text: })
    end
  end
end
