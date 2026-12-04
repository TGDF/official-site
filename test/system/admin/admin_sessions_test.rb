# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AdminSessionsTest < ApplicationSystemTestCase
    setup { sign_in admin_users(:admin) }

    test "lists every session" do
      listed = [ sessions(:keynote) ] + %w[議程一 議程二 議程三].map { |subject| Session.create!(subject:, description: "議程介紹") }

      visit admin_sessions_path

      listed.each { |session| assert_text session.subject }
    end

    test "edits a session" do
      session = sessions(:keynote)

      visit edit_admin_session_path(session)
      fill_in "session_subject", with: "New session Name"
      click_on "更新議程"

      assert_text "New session Name"
    end

    test "deletes a session" do
      session = sessions(:keynote)

      visit admin_sessions_path
      click_on_row session.subject, "刪除"

      assert_no_text session.subject
    end
  end
end
