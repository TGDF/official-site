# frozen_string_literal: true

module System
  # Signs in through the admin sign-in form, as an administrator does.
  module AdminSession
    def sign_in_through_form(admin = create(:admin_user, password: "Passw0rd$"), password: "Passw0rd$")
      visit new_admin_user_session_path
      fill_in "admin_user_email", with: admin.email
      fill_in "admin_user_password", with: password
      click_on "登入"
      # A browser submits the form asynchronously; the session exists once the browser leaves the
      # sign-in page. Waiting on the URL keeps Chrome from querying a node the navigation is removing.
      assert_no_current_path new_admin_user_session_path
      admin
    end
  end
end
