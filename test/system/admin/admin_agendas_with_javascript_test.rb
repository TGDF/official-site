# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AdminAgendasWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in create(:admin_user) }

    test "adds an agenda" do
      fill_new_agenda
      create_agenda

      assert_table text: "Example"
    end

    test "does not assign a translation when none is selected" do
      fill_new_agenda
      create_agenda

      assert_equal false, Agenda.last.translated?
    end

    test "assigns the selected time on create" do
      time = create(:agenda_time)

      fill_new_agenda
      select time.label, from: "agenda[time_id]"
      create_agenda

      assert_equal time, Agenda.last.time
    end

    test "leaves the room unset when none is picked" do
      create(:room)

      fill_new_agenda
      create_agenda

      assert_nil Agenda.last.room
    end

    test "leaves the time unset when none is picked" do
      create(:agenda_time)

      fill_new_agenda
      create_agenda

      assert_nil Agenda.last.time
    end

    test "renders begin_at as a free-form text field" do
      visit new_admin_agenda_path

      assert_field "agenda_begin_at", type: "text"
    end

    test "renders end_at as a free-form text field" do
      visit new_admin_agenda_path

      assert_field "agenda_end_at", type: "text"
    end

    test "keeps only the clock part of a submitted time" do
      fill_new_agenda
      fill_in "agenda_begin_at", with: "2026-07-16 16:30"
      fill_in "agenda_end_at", with: "2026-07-16 17:00"
      create_agenda

      agenda = Agenda.last
      assert_equal "16:30", agenda.begin_at
      assert_equal "17:00", agenda.end_at
    end

    private

    def fill_new_agenda
      visit new_admin_agenda_path
      fill_in "agenda_subject", with: "Example"
      fill_in_rich_text "agenda_description", with: "Example Content"
    end

    # The browser submits asynchronously; the record exists once the list is shown.
    def create_agenda
      click_on "新增議程"
      assert_current_path admin_agendas_path
    end
  end
end
