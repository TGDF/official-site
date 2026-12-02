# frozen_string_literal: true

RSpec.configure do |config|
  config.before(:suite) do
    DatabaseRewinder.clean_all
    Site.create!(name: 'Main Site', domain: TEST_SITE_DOMAIN, tenant_name: 'main')
  end

  config.before(type: :request) { host!(TEST_SITE_DOMAIN) }

  config.before do
    ActsAsTenant.current_tenant = Site.find_by(tenant_name: 'main')
  end

  config.after do
    ActsAsTenant.current_tenant = nil
  end
end
