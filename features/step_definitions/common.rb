# frozen_string_literal: true

When('I visit {string}') do |path|
  visit path
end

When('I click {string}') do |name|
  click_on name
end

When('I click {string} button') do |button_name|
  # A browser submits asynchronously: mark this page and wait for the next one to replace it.
  javascript = Capybara.current_driver == Capybara.javascript_driver
  execute_script('document.body.dataset.submitting = "true"') if javascript
  click_button button_name
  expect(page).to have_no_css('body[data-submitting]') if javascript
end

When('I click {string} on row {string}') do |clickable_name, text_in_row|
  # An exact cell match first, so a row whose text contains another row's text is not picked
  if has_xpath?("//tr[td='#{text_in_row}']")
    within :xpath, "//tr[td='#{text_in_row}']" do
      click_on clickable_name
    end
  else
    # A cell whose text includes more than the given text, such as a link with an icon
    within :xpath, "//tr[td[contains(., '#{text_in_row}')]]" do
      click_on clickable_name
    end
  end
end

When('I click link {string}') do |link_name|
  click_on link_name
end

When('I click first {string} link') do |link_text|
  first(:link, link_text).click
end

When('I click {string} in menu') do |menu_item|
  within :xpath, "//nav[contains(@id, 'main-menu')]" do
    click_on menu_item
  end
end

When('I click admin sidebar {string} in {string}') do |menu_item, menu_group|
  within 'nav[aria-label="Sidebar"]' do
    group_button = find('button', text: menu_group)
    expanded = -> { group_button['aria-expanded'] == 'true' }
    if Capybara.current_driver == Capybara.javascript_driver
      # admin.js loads deferred, so a click before Stimulus connects is lost; click until the group expands.
      page.document.synchronize do
        group_button.click unless expanded.call
        raise Capybara::ExpectationNotMet, "#{menu_group} did not expand" unless expanded.call
      end
    else
      group_button.click unless expanded.call
    end

    # The submenu becomes visible once the group expands
    within "##{group_button['aria-controls']}" do
      click_on menu_item
    end
  end
end

Then('I can see {string}') do |text|
  expect(page).to have_text(text)
end

Then('I can not see {string}') do |text|
  expect(page).to have_no_text(text)
end

Then('I can see {string} in menu') do |text|
  within :xpath, "//nav[contains(@id, 'main-menu')]" do
    expect(page).to have_text(text)
  end
end

Then('I can not see {string} in menu') do |text|
  within :xpath, "//nav[contains(@id, 'main-menu')]" do
    expect(page).to have_no_text(text)
  end
end

Then('I can see these items in table') do |table|
  table.hashes.each do |row|
    expect(page).to have_css('tr td', text: row[:text])
  end
end

Then('I should not see in the table') do |table|
  table.hashes.each do |row|
    expect(page).to have_no_css('tr td', text: row[:text])
  end
end
