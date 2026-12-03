# frozen_string_literal: true

module Ui
  # @display theme admin
  # A button that opens a panel of links, such as the admin account menu or the site switcher.
  #
  # - Level: Component
  # - Kind: Navigation
  # - Used in: app/views/admin/shared/_header.html.erb, app/views/admin/shared/_sidebar.html.erb
  class DropdownMenuComponentPreview < ViewComponent::Preview
    # The account menu at the end of the topbar: a header, then footer items under a rule.
    # @param align select {{ Ui::DropdownMenuComponent::PANELS.keys }}
    # @param open toggle
    def default(align: :end, open: true)
      render_with_template(locals: { align: align.to_sym, open: })
    end

    # The site switcher in the sidebar header: items with the current site marked, then a link footer.
    # @display max_width 256px
    # @param open toggle
    def site_switcher(open: true)
      render_with_template(locals: { open: })
    end

    # Items alone, without a header or footer.
    # @display max_width 256px
    # @param open toggle
    def items_only(open: true)
      render_with_template(locals: { open: })
    end
  end
end
