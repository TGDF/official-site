# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AdminSessionsWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in admin_users(:admin) }

    test "adds a session" do
      fill_new_session
      create_session

      assert_table text: "Example"
    end

    test "does not assign a translation when none is selected" do
      fill_new_session
      create_session

      assert_equal false, created_session.translated?
    end

    private

    def created_session
      Session.i18n.find_by!(subject: "Example")
    end

    def fill_new_session
      visit new_admin_session_path
      fill_in "session_subject", with: "Example"
      fill_in_rich_text "session_description", with: "Example Content"
    end

    # The browser submits asynchronously; the record exists once the list is shown.
    def create_session
      click_on "新增議程"
      assert_current_path admin_sessions_path
    end
  end
end
