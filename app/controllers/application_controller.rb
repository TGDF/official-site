# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include TenantSite
  include Localizable
  include Previewable
  include NavigationItem
  include DefaultDomain
  include MarkdownNegotiation
  include SiteSection

  before_action :ensure_site_created!, unless: :devise_controller?

  layout :layout_by_resource

  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  def default_url_options(options = {})
    { lang: current_locale }.merge(options)
  end

  # A year's front answers in its own look. The admin, a host without a site and a request for another
  # format have no such page, so they take the static one.
  def not_found
    return render("errors/not_found", status: :not_found) if tenant_site? && !admin_portal? && request.format.html?

    render(file: "public/404.html", status: :not_found, layout: false)
  end

  def ensure_site_created!
    return if current_site&.domain == request.host

    raise ActiveRecord::RecordNotFound
  end

  protected

  # A sign-in on the default domain returns to the year's host the administrator came from.
  def after_sign_in_path_for(resource)
    return_url = session.delete(:admin_return_url)
    return return_url if admin_host_url?(return_url)

    stored_location_for(resource) || admin_root_path
  end

  # Signing out leaves the admin; a host without a site has no front page to land on.
  def after_sign_out_path_for(_scope)
    new_admin_user_session_path
  end

  private

  def layout_by_resource
    return "admin_login" if devise_admin_user_controller?
    return "admin" if admin_portal?

    "application"
  end

  def devise_admin_user_controller?
    devise_controller? && resource_name == :admin_user
  end

  def admin_portal?
    params[:controller].start_with?("admin/")
  end
end
