# frozen_string_literal: true

# One sign-in covers every year: the cookie belongs to the default domain and the year
# hosts under it. A single-label host such as localhost cannot carry a cookie domain.
domain = Settings.site.default_domain
Rails.application.config.session_store(
  :cookie_store,
  key: Settings.site.session_key,
  domain: domain.include?(".") ? %W[.#{domain} #{domain}] : nil,
  secure: !Rails.env.local?
)
