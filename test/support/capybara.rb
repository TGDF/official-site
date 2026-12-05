# frozen_string_literal: true

require "capybara"

# The site under test is found by host. Browsers resolve *.localhost to loopback
# (RFC 6761), so a browser reaches the test server under this domain on its own.
TEST_SITE_DOMAIN = "www.example.localhost"

Capybara.app_host = "http://#{TEST_SITE_DOMAIN}"
Capybara.always_include_port = true
# A browser works asynchronously; on a loaded CI runner two seconds is not always enough.
Capybara.default_max_wait_time = 5
# Test hooks are `data-testid` attributes, which LooksHelper#test_id renders only in tests.
Capybara.test_id = "data-testid"
