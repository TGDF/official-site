# frozen_string_literal: true

module Admin
  module SidebarHelper
    include NavbarHelper

    def current_admin_path_under?(path)
      current_path_under?(path, root: admin_root_path)
    end

    def admin_sidebar_item(name, path, icon:)
      render Ui::NavItemComponent.new(name:, path:, icon:, current: current_admin_path_under?(path), size: :sm, list_item: false)
    end

    # A group of sidebar items under the label admin.shared.sidebar.<key>, marking the item on or
    # above the request's path. The key, not the translated label, names the submenu so every
    # group keeps a distinct id in any locale.
    def admin_sidebar_treeview(key, icon:, &)
      group = Ui::SidebarGroupComponent.new(id: "#{key}-submenu", label: t("admin.shared.sidebar.#{key}"), icon:,
                                            current_page: method(:current_admin_path_under?))
      render(group, &)
    end
  end
end
