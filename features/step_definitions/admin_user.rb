# frozen_string_literal: true

Given('an user logged as admin') do
  user = create(:admin_user, password: 'Passw0rd$')
  visit '/admin/sign_in'
  fill_in 'admin_user_email', with: user.email
  fill_in 'admin_user_password', with: 'Passw0rd$'
  click_on '登入'
  # A browser submits the form asynchronously; the session exists once the form is gone.
  expect(page).to have_no_field('admin_user_password')
end
