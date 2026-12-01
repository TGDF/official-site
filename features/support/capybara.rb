# frozen_string_literal: true

require Rails.root.join('spec/support/capybara')
require Rails.root.join('spec/support/capybara_chrome_reset')

# cucumber-rails switches to this driver for @javascript scenarios; Capybara's own
# default is Firefox.
Capybara.javascript_driver = :selenium_chrome_headless
