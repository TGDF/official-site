# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AdminAgendasTest < ApplicationSystemTestCase
    setup { sign_in admin_users(:admin) }

    test "lists every agenda" do
      listed = [ agendas(:keynote) ] + %w[議程一 議程二 議程三].map { |subject| Agenda.create!(subject:, description: "議程介紹") }

      visit admin_agendas_path

      listed.each { |agenda| assert_text agenda.subject }
    end

    test "edits an agenda" do
      agenda = agendas(:keynote)

      visit edit_admin_agenda_path(agenda)
      fill_in "agenda_subject", with: "New agenda Name"
      click_on "更新議程"

      assert_text "New agenda Name"
    end

    test "assigns the selected time on update" do
      time = AgendaTime.create!(day: agenda_days(:day_one), label: "Day 1 - 10:00 - 10:30", order: 2)
      agenda = agendas(:keynote)

      visit edit_admin_agenda_path(agenda)
      select time.label, from: "agenda[time_id]"
      click_on "更新議程"

      assert_equal time, agenda.reload.time
    end

    test "deletes an agenda" do
      agenda = agendas(:keynote)

      visit admin_agendas_path
      click_on_row agenda.subject, "刪除"

      assert_no_text agenda.subject
    end
  end
end
