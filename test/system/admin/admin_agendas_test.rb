# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AdminAgendasTest < ApplicationSystemTestCase
    setup { sign_in create(:admin_user) }

    test "lists every agenda" do
      agendas = create_list(:agenda, 5)

      visit admin_agendas_path

      agendas.each { |agenda| assert_text agenda.subject }
    end

    test "edits an agenda" do
      agenda = create(:agenda)

      visit edit_admin_agenda_path(agenda)
      fill_in "agenda_subject", with: "New agenda Name"
      click_on "更新議程"

      assert_text "New agenda Name"
    end

    test "assigns the selected time on update" do
      time = create(:agenda_time)
      agenda = create(:agenda)

      visit edit_admin_agenda_path(agenda)
      select time.label, from: "agenda[time_id]"
      click_on "更新議程"

      assert_equal time, agenda.reload.time
    end

    test "deletes an agenda" do
      agenda = create(:agenda)

      visit admin_agendas_path
      within first("td", text: agenda.subject).first(:xpath, ".//..") do
        click_on "刪除"
      end

      assert_no_text agenda.subject
    end
  end
end
