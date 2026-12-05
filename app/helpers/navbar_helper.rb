# frozen_string_literal: true

# Whether a navigation entry leads to the page being shown, for the site header and the admin's sidebar.
module NavbarHelper
  # The root, `root:`, is current only on itself, since every path is under it.
  def current_path_under?(path, root: root_path)
    path = url_for(path)
    return false if path == root && request.path != path

    uri = URI(path)
    current_path_match?(uri) && current_params_under?(uri)
  end

  def current_path_match?(uri)
    return request.path.start_with?(uri.path) if params[:id].present?

    request.path == uri.path
  end

  def current_params_under?(uri)
    (URI.decode_www_form(uri.query || "") - request.params.to_a).empty?
  end
end
