# frozen_string_literal: true

require Rails.root.join('test/support/capybara')
require Rails.root.join('test/support/capybara_chrome_reset')

# Capybara's headless Chrome, keeping the page's console output so a failed scenario can save it.
Capybara.register_driver :headless_chrome_with_console do |app|
  Capybara::Selenium::Driver.load_selenium
  options = Selenium::WebDriver::Chrome::Options.new(
    args: %w[--headless=new --disable-site-isolation-trials],
    logging_prefs: { browser: 'ALL' }
  )
  Capybara::Selenium::Driver.new(app, browser: :chrome, options:)
end

# cucumber-rails switches to this driver for @javascript scenarios; Capybara's own
# default is Firefox.
Capybara.javascript_driver = :headless_chrome_with_console
