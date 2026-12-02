# frozen_string_literal: true

require "capybara/selenium/driver"

# Capybara 3.40 resets Chrome by clearing the storage of the origin "*", which Chrome 158
# rejects with "* is not a valid URL" (teamcapybara/capybara#2865). Until a release fixes
# it, the reset clears every cookie instead; no test here keeps state in local storage.
# Applies to 3.40.0 only, so the next Capybara release retires it.
if Capybara::VERSION == "3.40.0"
  module ChromeResetWithoutWildcardOrigin
    private

    def execute_cdp(cmd, params = {})
      return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

      super("Network.clearBrowserCookies")
    end
  end

  Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcardOrigin)
end
