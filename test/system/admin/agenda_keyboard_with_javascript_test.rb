# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  # The agenda editor's changes from the keyboard: Space picks an unscheduled session or a room up
  # and puts it down, Left and Right carry a session to the next list that takes it, and a focused
  # slot moves or resizes by arrows. Focus stays on what was moved after the saved editor replaces the old one.
  class AgendaKeyboardWithJavaScriptTest < JavaScriptSystemTestCase
    setup do
      sign_in_as_admin
      execute_script("localStorage.clear()")
      page.current_window.resize_to(1600, 1800)
      @day = days(:day_one)
      @first, @second = [ 1, 2 ].map { |order| Room.create!(name: "R#{order}", order:) }
    end

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "puts a session into the next empty slot with Space, Right and Space" do
      slot = place("10:00", "11:00", @first)
      visit admin_agenda_path

      session = find("agenda-tray agenda-session[value='#{keynote.id}']")
      session.send_keys(:space, :right, :space)

      assert_css "agenda-slot[session='#{keynote.id}']", text: keynote.subject
      assert_equal keynote, slot.reload.session
    end

    test "moves a room a column with Space, an arrow and Space" do
      visit admin_agenda_path

      find("agenda-room", text: "R2").send_keys(:space, :left, :space)

      assert_css "agenda-room:first-of-type", text: "R2"
      # The room is drawn in its new column before it is saved.
      page.document.synchronize do
        names = Room.where(id: [ @first.id, @second.id ]).map(&:name)
        raise Capybara::ExpectationNotMet, "Rooms are saved as #{names}" unless names == %w[R2 R1]
      end
      assert_css "agenda-room:focus", text: "R2"
    end

    test "moves a focused slot a step later and a room across with the arrows" do
      slot = place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path

      slot_link("報到").send_keys(:down)
      assert_css "agenda-slot", text: "10:15–11:15"
      slot_link("報到").send_keys(:right)
      assert_css "agenda-slot[lane='1']", text: "10:15–11:15"

      slot = Slot.find(slot.id)
      assert_equal [ "10:15", [ @second.id ] ], [ slot.starts_at.strftime("%H:%M"), slot.room_ids ]
      assert_equal edit_admin_slot_path(slot), focused("pathname")
    end

    test "lengthens a focused slot and widens it over the next room with Shift and the arrows" do
      slot = place("10:00", "11:00", @first, title: "開幕")
      visit admin_agenda_path

      slot_link("開幕").send_keys(%i[shift down])
      assert_css "agenda-slot", text: "10:00–11:15"
      slot_link("開幕").send_keys(%i[shift right])
      assert_css "agenda-slot[span='2']"

      slot = Slot.find(slot.id)
      assert_equal [ "11:15", [ @first.id, @second.id ] ], [ slot.ends_at.strftime("%H:%M"), slot.room_ids.sort ]
    end

    private

    def keynote = sessions(:keynote)

    def place(starts_at, ends_at, *rooms, **attributes)
      Slot.create!(day: @day, starts_at:, ends_at:, room_ids: rooms.map(&:id), **attributes)
    end

    def slot_link(title) = find("agenda-slot a", text: title)

    # What the focused element says of itself: an attribute, or a property when it has none.
    def focused(name) = page.evaluate_script("((el) => el.getAttribute(arguments[0]) ?? el[arguments[0]])(document.activeElement)", name)
  end
end
