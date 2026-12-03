# frozen_string_literal: true

module Ui
  # Help text under a form control.
  #
  # - Level: Element
  # - Kind: Form controls
  # - Used in: app/components/ui/field_component.rb (`f.field(hint:)`), app/views/admin/users/_form.html.erb
  # @display theme admin
  class HintComponentPreview < ViewComponent::Preview
    # A hint at the chosen size.
    # @param size select {{ Ui::HintComponent::SIZES.keys }}
    # @param text text
    def default(size: :sm, text: "Leave blank to keep the current password")
      render(Ui::HintComponent.new(size: size.to_sym)) { text }
    end
  end
end
