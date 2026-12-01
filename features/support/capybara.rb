# frozen_string_literal: true

require Rails.root.join('spec/support/capybara')
require Rails.root.join('spec/support/capybara_chrome_reset')

# Capybara's own headless Chrome (:selenium_chrome_headless), plus the test site's host
# mapping; cucumber-rails switches to it for @javascript scenarios.
Capybara.register_driver(:selenium_chrome_headless_test_site) do |app|
  Capybara::Selenium::Driver.load_selenium
  options = Selenium::WebDriver::Chrome::Options.new(
    args: [ '--headless=new', '--disable-site-isolation-trials', TEST_SITE_HOST_RESOLVER ]
  )
  Capybara::Selenium::Driver.new(app, browser: :chrome, options:)
end
Capybara.javascript_driver = :selenium_chrome_headless_test_site
