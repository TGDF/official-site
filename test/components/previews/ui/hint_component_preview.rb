# frozen_string_literal: true

module Ui
  # Help text under a form control, in the Field that places it.
  #
  # - Level: Element
  # - Kind: Form controls
  # - Used in: app/components/ui/field_component.rb (`f.field(hint:)`), app/views/admin/users/_form.html.erb
  # @display theme admin
  class HintComponentPreview < ViewComponent::Preview
    # A hint under its control, as under the password of an existing user.
    # @param text text
    def default(text: "留空則不變更密碼")
      render_with_template(locals: { text: })
    end
  end
end
