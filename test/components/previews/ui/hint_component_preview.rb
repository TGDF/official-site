# frozen_string_literal: true

module Ui
  # Help text under a form control, in the Field that places it.
  #
  # - Level: Element
  # - Kind: Form controls
  # - Used in: app/components/ui/field_component.rb (`f.field(hint:)`), app/views/admin/users/_form.html.erb
  # @display theme admin
  class HintComponentPreview < ViewComponent::Preview
    # A hint at the chosen size under its control: small in `f.field(hint:)`, extra small
    # under the password of an existing user.
    # @param size select {{ Ui::HintComponent::SIZES.keys }}
    # @param text text
    def default(size: :sm, text: "留空則不變更密碼")
      render_with_template(locals: { size: size.to_sym, text: })
    end
  end
end
