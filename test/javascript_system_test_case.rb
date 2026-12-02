# frozen_string_literal: true

require "application_system_test_case"

# System tests whose page needs JavaScript, run in headless Chrome.
class JavaScriptSystemTestCase < ApplicationSystemTestCase
  driven_by :selenium, using: :headless_chrome do |options|
    options.add_option("goog:loggingPrefs", { browser: "ALL" })
  end

  # Rails saves a failed test's screenshot to tmp/screenshots; the browser console goes beside it,
  # so a failure that does not reproduce locally can still be read from CI's upload.
  def before_teardown
    save_failed_console_log unless passed? || skipped?
    super
  end

  private

  def save_failed_console_log
    lines = page.driver.browser.logs.get(:browser).map { |entry| "#{entry.time.iso8601(3)} #{entry.level} #{entry.message}" }
    path = Rails.root.join("tmp/screenshots/failures_#{name}.console.log")
    FileUtils.mkdir_p(path.dirname)
    File.write(path, lines.join("\n"))
  end
end
