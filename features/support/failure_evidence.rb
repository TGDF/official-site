# frozen_string_literal: true

# A failed browser scenario leaves its screenshot, page and console output in tmp/capybara,
# which CI uploads, so a failure that does not reproduce locally can still be read.
# Registered after cucumber-rails, so it runs before the session is reset.
After do |scenario|
  next unless scenario.failed? && Capybara.current_driver == Capybara.javascript_driver

  path = Rails.root.join('tmp/capybara', scenario.location.to_s.tr('/:', '__'))
  page.save_screenshot("#{path}.png")
  page.save_page("#{path}.html")
  console = page.driver.browser.logs.get(:browser).map { |entry| "#{entry.time.iso8601(3)} #{entry.level} #{entry.message}" }
  File.write("#{path}.console.log", console.join("\n"))
end
