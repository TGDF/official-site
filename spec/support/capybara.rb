# frozen_string_literal: true

# The site under test is found by host, so the browser resolves the test site's domain to
# the test server instead of through DNS.
TEST_SITE_HOST_RESOLVER = '--host-resolver-rules=MAP www.example.com 127.0.0.1'

Capybara.app_host = 'http://www.example.com'
Capybara.always_include_port = true
# A browser works asynchronously; on a loaded CI runner two seconds is not always enough.
Capybara.default_max_wait_time = 5
