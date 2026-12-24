# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  # A link or button in a menu; the current entry is marked with aria-current and drawn as selected.
  # Each scenario renders the item in an open site switcher, the sidebar header menu it is used in.
  #
  # - Level: Atom
  # - Kind: Actions
  # - Used in: app/components/ui/menu_component.html.erb
  class MenuItemComponentPreview < ViewComponent::Preview
    # An item that is not the current page: a site (`default`), or the footer link to every site under a site (`link`).
    # @param variant select {{ DesignSystem.registry.values(:menu_item, :variant) }}
    def default(variant: :default)
      render_with_template(locals: { variant: variant.to_sym })
    end

    # The current site, above a site that is not current.
    def current
      render_with_template
    end

    # An item that submits with a method, so it renders as a button in a form, as sign out does in the account menu.
    def with_method
      render_with_template
    end

    # The current site above one that is not, in the front theme.
    # @display theme front
    def front
      render_with_template(template: "ui/menu_item_component_preview/current")
    end
  end
end
