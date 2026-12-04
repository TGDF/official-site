# frozen_string_literal: true

# Passkeys belong to the default domain, so every passkey page lives there; the session
# cookie covers the year hosts, which a sign-in may return to.
module DefaultDomain
  extend ActiveSupport::Concern

  private

  def default_domain = Settings.site.default_domain

  def require_default_domain
    return if request.host == default_domain
    return head(:not_found) unless request.get? || request.head?
    return reload_without_turbo if request.headers["X-Turbo-Request-Id"].present?

    redirect_to "#{request.protocol}#{default_domain}#{request.port_string}#{request.fullpath}", allow_other_host: true
  end

  # Turbo fetches pages and cannot follow a redirect to another host, so it is told to load
  # this page in full, which the browser then redirects.
  def reload_without_turbo
    render html: helpers.tag.html(helpers.tag.head(helpers.tag.meta(name: "turbo-visit-control", content: "reload"))),
           layout: false
  end

  # Only hosts the session cookie covers may be returned to: the default domain and its subdomains.
  def admin_host_url?(url)
    host = URI.parse(url.to_s).host.to_s
    host == default_domain || host.end_with?(".#{default_domain}")
  rescue URI::InvalidURIError
    false
  end
end
