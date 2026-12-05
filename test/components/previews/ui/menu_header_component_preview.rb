# frozen_string_literal: true

module Ui
  # @display theme admin
  # Text that labels a menu, such as the signed-in account; a long address is truncated.
  # Rendered in the open account menu at the end of the topbar, where it is used.
  #
  # - Level: Part of Menu (alias for callers not yet moved; Menu draws its header itself)
  # - Kind: Navigation
  # - Used in: app/views/admin/shared/_header.html.erb
  class MenuHeaderComponentPreview < ViewComponent::Preview
    # The signed-in account above the menu's items.
    # @param text text
    def default(text: "admin@example.com")
      render_with_template(locals: { text: })
    end
  end
end
