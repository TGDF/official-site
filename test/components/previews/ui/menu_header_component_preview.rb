# frozen_string_literal: true

module Ui
  # @display theme admin
  # @display max_width 256px
  # Text that labels a dropdown menu panel, such as the signed-in account.
  #
  # - Level: Part of DropdownMenu
  # - Kind: Navigation
  # - Used in: app/views/admin/shared/_header.html.erb
  class MenuHeaderComponentPreview < ViewComponent::Preview
    # The header above an item inside an open menu panel.
    # @param text text
    def default(text: "admin@example.com")
      render_with_template(locals: { text: })
    end
  end
end
