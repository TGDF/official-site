# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AdminAgendasWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in admin_users(:admin) }

    test "adds an agenda" do
      fill_new_agenda
      create_agenda

      assert_table text: "Example"
    end

    test "does not assign a translation when none is selected" do
      fill_new_agenda
      create_agenda

      assert_equal false, created_agenda.translated?
    end

    test "assigns the selected time on create" do
      time = agenda_times(:opening)

      fill_new_agenda
      select time.label, from: "agenda[time_id]"
      create_agenda

      assert_equal time, created_agenda.time
    end

    test "leaves the room unset when none is picked" do
      # The main_hall room exists and stays unpicked.
      fill_new_agenda
      create_agenda

      assert_nil created_agenda.room
    end

    test "leaves the time unset when none is picked" do
      # The opening time exists and stays unpicked.
      fill_new_agenda
      create_agenda

      assert_nil created_agenda.time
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

      agenda = created_agenda
      assert_equal "16:30", agenda.begin_at
      assert_equal "17:00", agenda.end_at
    end

    private

    def created_agenda
      Agenda.i18n.find_by!(subject: "Example")
    end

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
