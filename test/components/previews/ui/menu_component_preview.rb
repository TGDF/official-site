# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  # Actions or links from a button, on ui-sdk Menu: the account menu at the end of the topbar, or the site
  # switcher filling the sidebar header. Each scenario renders the menu inside the frame it is used in.
  # Its entries are MenuItems, which only show here: a site or a page, the current one marked, a link to
  # every site, and signing out, which submits a form.
  #
  # - Level: Molecule
  # - Kind: Navigation
  # - Used in: app/views/admin/shared/_header.html.erb, app/views/admin/shared/_sidebar.html.erb
  class MenuComponentPreview < ViewComponent::Preview
    # The menu in its real place for each alignment. `end` is the account menu in the topbar, as wide as its
    # avatar, with a header and footer items. `start` is the site switcher filling the sidebar header, with the
    # current site marked and a link footer.
    # The trigger is as wide as its content in the topbar and fills the sidebar header.
    # @param align select {{ Ui::MenuComponent::ALIGNS.keys }}
    # @param width select {{ %i[full fit] }}
    # @param open toggle
    def default(align: :end, width: nil, open: true)
      align = align.to_sym
      render_with_template(locals: { align:, width: (width || (align == :start ? :full : :fit)).to_sym, open: })
    end

    # The site switcher for an editor who is not a super admin: items alone, without the footer.
    # @param open toggle
    def items_only(open: true)
      render_with_template(locals: { open: })
    end
  end
end
