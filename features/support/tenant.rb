# frozen_string_literal: true

# Clean first so no data left by another run takes the main Site's domain
BeforeAll do
  DatabaseRewinder.clean_all
end

Before do |_scenario|
  ActsAsTenant.current_tenant = Site.create!(name: 'Main Site', domain: TEST_SITE_DOMAIN, tenant_name: 'main')
end

# Ensure run after the main tenant is created
Before('@night_market_enabled') do |_scenario|
  site = Site.find_by(tenant_name: 'main')
  site.update(night_market_enabled: true)
end

Before('@streaming') do |_scenario|
  site = Site.find_by(tenant_name: 'main')
  site.update(streaming_enabled: true)
end

Before('@cfp_mode') do |_scenario|
  site = Site.find_by(tenant_name: 'main')
  site.update(cfp_only_mode: true)
end

After do
  ActsAsTenant.current_tenant = nil
  DatabaseRewinder.clean_all
end
