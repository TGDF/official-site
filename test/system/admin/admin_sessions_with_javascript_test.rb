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

    test "assigns the selected time on create" do
      time = agenda_times(:opening)

      fill_new_session
      select time.label, from: "session[time_id]"
      create_session

      assert_equal time, created_session.time
    end

    test "leaves the room unset when none is picked" do
      # The main_hall room exists and stays unpicked.
      fill_new_session
      create_session

      assert_nil created_session.room
    end

    test "leaves the time unset when none is picked" do
      # The opening time exists and stays unpicked.
      fill_new_session
      create_session

      assert_nil created_session.time
    end

    test "renders begin_at as a free-form text field" do
      visit new_admin_session_path

      assert_field "session_begin_at", type: "text"
    end

    test "renders end_at as a free-form text field" do
      visit new_admin_session_path

      assert_field "session_end_at", type: "text"
    end

    test "keeps only the clock part of a submitted time" do
      fill_new_session
      fill_in "session_begin_at", with: "2026-07-16 16:30"
      fill_in "session_end_at", with: "2026-07-16 17:00"
      create_session

      session = created_session
      assert_equal "16:30", session.begin_at
      assert_equal "17:00", session.end_at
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
