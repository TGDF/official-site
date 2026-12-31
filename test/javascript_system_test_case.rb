# frozen_string_literal: true

require "application_system_test_case"

# System tests whose page needs JavaScript, run in headless Chrome.
class JavaScriptSystemTestCase < ApplicationSystemTestCase
  driven_by :selenium, using: :headless_chrome do |options|
    # Capybara's own headless Chrome passes this too: with site isolation on, Chrome can drop a node
    # mid-query with "Node with given id does not belong to the document".
    options.add_argument("--disable-site-isolation-trials")
    # A host without a mouse would keep every `hover:` style from applying.
    options.add_argument("--blink-settings=primaryHoverType=2,availableHoverTypes=2,primaryPointerType=4,availablePointerTypes=4")
    options.add_option("goog:loggingPrefs", { browser: "ALL" })
  end

  # Rails saves a failed test's screenshot to tmp/screenshots; the browser console goes beside it,
  # so a failure that does not reproduce locally can still be read from CI's upload.
  def before_teardown
    save_failed_console_log unless passed? || skipped?
    super
  end

  private

  # How far below an element's top WebDriver counts its offsets from: the centre of the part inside
  # the window, which is not the element's own once it runs past the window's edge.
  def centre_in_view(element)
    evaluate_script(<<~JS, element)
      (({ top, bottom }) => (Math.max(top, 0) + Math.min(bottom, window.innerHeight)) / 2 - top)(arguments[0].getBoundingClientRect())
    JS
  end

  # Once the part has kept its place and its opacity for some frames, so a move about to start counts too.
  def settle(part)
    page.evaluate_async_script(<<~JS, part)
      const [part, done] = arguments
      const look = () => JSON.stringify([part.getBoundingClientRect(), getComputedStyle(part).opacity])
      let last, still = 0
      const watch = () => {
        still = look() === last ? still + 1 : 0
        last = look()
        still > 10 ? done() : requestAnimationFrame(watch)
      }
      watch()
    JS
  end

  def save_failed_console_log
    lines = page.driver.browser.logs.get(:browser).map { |entry| "#{entry.time.iso8601(3)} #{entry.level} #{entry.message}" }
    path = Rails.root.join("tmp/screenshots/failures_#{name}.console.log")
    FileUtils.mkdir_p(path.dirname)
    File.write(path, lines.join("\n"))
  end
end
