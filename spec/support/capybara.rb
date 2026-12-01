# frozen_string_literal: true

# JavaScript tests drive headless Chrome against the test server. The site under test is
# found by host, so Chrome resolves the test site's domain to the server instead of DNS.
Capybara.register_driver(:headless_chrome) do |app|
  options = Selenium::WebDriver::Chrome::Options.new(
    args: %w[--headless=new --window-size=1400,1000 --host-resolver-rules=MAP\ www.example.com\ 127.0.0.1]
  )
  # Capybara 3.40 resets Chrome with an origin of "*", which Chrome 158 rejects
  # (teamcapybara/capybara#2865); Selenium Manager fetches 157 until a fixed release.
  options.browser_version = '157'

  Capybara::Selenium::Driver.new(app, browser: :chrome, options:)
end

Capybara.javascript_driver = :headless_chrome
# A browser works asynchronously; on a loaded CI runner two seconds is not always enough.
Capybara.default_max_wait_time = 5
Capybara.app_host = 'http://www.example.com'
Capybara.always_include_port = true
