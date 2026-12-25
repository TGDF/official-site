# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display max_width 288px
  # Actions or links from a button, on ui-sdk Menu. Its entries are MenuItems, which only show here: a site
  # or a page, the current one marked, a link to every site, and signing out, which submits a form.
  #
  # - Level: Molecule
  # - Kind: Navigation
  # - Used in: app/views/admin/shared/_header.html.erb, app/views/admin/shared/_sidebar.html.erb
  class MenuComponentPreview < ViewComponent::Preview
    # The site switcher: a mark and a name on the trigger, the current site marked, and a footer link.
    # `width` makes the trigger as wide as its content or its frame; `align` lines the panel up with one of
    # its edges.
    # @param align select {{ Ui::MenuComponent::ALIGNS.keys }}
    # @param width select [full, auto]
    # @param open toggle
    def default(align: :start, width: :full, open: true)
      render_with_template(locals: { align: align.to_sym, width: width.to_sym, open: })
    end

    # The account menu: an avatar alone on the trigger, and the account's email over the items.
    # @param open toggle
    def account(open: true)
      render_with_template(locals: { open: })
    end
  end
end
