# frozen_string_literal: true

module TenantSite
  extend ActiveSupport::Concern

  included do
    set_current_tenant_through_filter
    before_action :set_tenant

    helper_method :tenant_site?
    helper_method :current_site
  end

  def set_tenant
    return nil if request.host.blank?

    site = Site.find_by(domain: request.host)
    set_current_tenant(site) if site.present?
  end

  def current_site
    ActsAsTenant.current_tenant
  end

  def tenant_site?
    current_site.present?
  end
end
