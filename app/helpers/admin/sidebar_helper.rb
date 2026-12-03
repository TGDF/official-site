# frozen_string_literal: true

module Admin
  module SidebarHelper
    def current_admin_path_under?(path)
      path = url_for(path)
      return false if path == admin_root_path && request.path != path

      uri = URI(path)
      current_admin_path_match?(uri) && current_admin_params_under?(uri)
    end

    def current_admin_path_match?(uri)
      return request.path.start_with?(uri.path) if params[:id].present?

      request.path == uri.path
    end

    def current_admin_params_under?(uri)
      (URI.decode_www_form(uri.query || "") - request.params.to_a).empty?
    end

    def admin_sidebar_item(name, path, icon:)
      render(Ui::SidebarItemComponent.new(href: path, icon:, current: current_admin_path_under?(path))) { name }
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
