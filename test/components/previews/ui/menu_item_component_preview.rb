# frozen_string_literal: true

module Ui
  # @display theme admin
  # @display max_width 256px
  # A link or button in a dropdown menu panel; the current entry is marked with aria-current.
  #
  # - Level: Part of DropdownMenu
  # - Kind: Actions
  # - Used in: app/components/ui/dropdown_menu_component.rb
  class MenuItemComponentPreview < ViewComponent::Preview
    # A link item inside an open menu panel.
    # @param variant select {{ Ui::MenuItemComponent::VARIANTS.keys }}
    # @param current toggle
    def default(variant: :default, current: false)
      render_with_template(locals: { variant: variant.to_sym, current: })
    end

    # An item that submits with a method, so it renders as a button in a form.
    def with_method
      render_with_template
    end
  end
end
