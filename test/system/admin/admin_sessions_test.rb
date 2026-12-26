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

    test "groups the sessions by day in the order they start, the unscheduled first" do
      day = days(:day_one)
      schedule("下午場", day, "14:00", "15:00")
      schedule("早場", day, "09:00", "10:00", speakers: [ speakers(:speaker) ], language: "EN", translated_language: "ZH")

      visit admin_sessions_path

      listed = [ "尚未排入 1 場", sessions(:keynote).subject, "Day 1 2 場", "早場", "下午場" ]
      assert_equal listed, all("tbody th, tbody td a").map(&:text) & listed
      within("tr", text: "早場") { [ "09:00 - 10:00", "範例講者", rooms(:main_hall).name, "EN → ZH" ].each { assert_text it } }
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

    private

    def schedule(subject, day, starts_at, ends_at, **)
      session = Session.create!(subject:, description: "議程介紹", **)
      Slot.create!(day:, starts_at:, ends_at:, room_ids: [ rooms(:main_hall).id ], session_id: session.id)
    end
  end
end
