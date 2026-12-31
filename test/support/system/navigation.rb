# frozen_string_literal: true

module System
  # Moves around the site and the admin the way a visitor clicks.
  module Navigation
    # Clicks a button and, in a browser, waits until the next page replaces this one.
    def submit_with(button)
      execute_script('document.body.dataset.submitting = "true"') if browser?
      click_button button
      assert_no_css "body[data-submitting]" if browser?
    end

    # Clicks inside the table row that holds the text: an exact cell first, so a row whose
    # text contains another row's is not picked, then a cell holding more, such as a link with an icon.
    def click_on_row(row_text, clickable)
      exact = "//tr[td='#{row_text}']"
      row = has_xpath?(exact, wait: 0) ? exact : "//tr[td[contains(., '#{row_text}')]]"
      within(:xpath, row) { click_on clickable }
    end

    def visit_admin(item, group:)
      visit admin_root_path
      click_admin_sidebar item, group:
    end

    def click_admin_sidebar(item, group:)
      within 'nav[aria-label="側邊選單"]' do
        group_button = find("button", text: group)
        expand_sidebar_group(group_button)
        # The submenu becomes visible once the group expands, and its items move until it is fully open.
        submenu = find("##{group_button['aria-controls']}")
        settle submenu if browser?
        within(submenu) { click_on item }
      end
    end

    def within_main_menu(&)
      within(:xpath, "//nav[contains(@id, 'main-menu')]", &)
    end

    private

    def browser?
      !page.driver.is_a?(Capybara::RackTest::Driver)
    end

    def expand_sidebar_group(group_button)
      expanded = -> { group_button["aria-expanded"] == "true" }
      return group_button.click unless browser? || expanded.call

      # admin.js loads deferred, so a click before Stimulus connects is lost; click until the group expands.
      page.document.synchronize do
        group_button.click unless expanded.call
        raise Capybara::ExpectationNotMet, "#{group_button.text} did not expand" unless expanded.call
      end
    end
  end
end
