# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  # The agenda editor's drags: a slot moves or resizes, a session goes in or out of a slot, and a
  # room changes column. Each one saves at once, and one the server refuses opens its form.
  class AgendaDragsWithJavaScriptTest < JavaScriptSystemTestCase
    # A five-minute row is 0.75rem, 12px at the browser's default font size.
    ROW = 12

    setup do
      sign_in_as_admin
      execute_script("localStorage.clear()")
      page.current_window.resize_to(1600, 1800)
      @day = days(:day_one)
      @first, @second = [ 1, 2 ].map { |order| Room.create!(name: "R#{order}", order:) }
    end

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "moves a slot to another room and time, keeping its length and session" do
      slot = place("10:00", "11:00", @first, session_id: sessions(:keynote).id)
      visit admin_agenda_path

      drag(at(@first, "10:30"), at(@second, "13:30"))

      assert_css "a[data-update-url]", text: "13:00 - 14:00"
      slot = Slot.find(slot.id)
      assert_equal [ "13:00", "14:00" ], [ slot.starts_at, slot.ends_at ].map { |time| time.strftime("%H:%M") }
      assert_equal [ @second.id ], slot.room_ids
      assert_equal sessions(:keynote), slot.session
    end

    test "moves a slot a step without opening its form when the drag ends on it" do
      slot = place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path
      execute_script(<<~JS)
        window.followedClicks = 0
        document.addEventListener("click", (event) => { if (!event.defaultPrevented) window.followedClicks++ })
      JS

      drag(at(@first, "10:30"), at(@first, "10:50"))

      assert_css "a[data-update-url]", text: "10:15 - 11:15"
      assert_equal 0, evaluate_script("window.followedClicks")
      assert_equal "10:15", Slot.find(slot.id).starts_at.strftime("%H:%M")
    end

    test "opens a moved slot's form with the reason when another slot is there" do
      slot = place("10:00", "11:00", @first, title: "報到")
      place("13:00", "14:00", @second, title: "午休")
      visit admin_agenda_path

      drag(at(@first, "10:30"), at(@second, "13:30"))

      assert_css "dialog[open]", text: /編輯時段.*衝突/m
      assert_equal "10:00", slot.reload.starts_at.strftime("%H:%M")
    end

    test "leaves a slot where it is when it is dropped off the rooms" do
      slot = place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path

      drag(at(@first, "10:30"), find("main a", text: "新增時段"))

      assert_css "a[data-update-url]:not([data-moving])", text: "10:00 - 11:00"
      assert_no_css "dialog[open]"
      assert_equal [ "10:00", [ @first.id ] ], Slot.find(slot.id).then { [ _1.starts_at.strftime("%H:%M"), _1.room_ids ] }
    end

    test "moves a slot pressed on its border rather than resizing it" do
      slot = place("10:00", "11:00", @second, session_id: sessions(:keynote).id)
      visit admin_agenda_path
      link = find("a[data-update-url]")

      drag([ link, 1 - (link.native.size.width / 2), 0 ], at(@first, "10:30"))

      assert_css "a[data-update-url][data-lane='0'][data-span='1']"
      assert_equal [ @first.id ], Slot.find(slot.id).room_ids
    end

    test "moves a slot's end with its bottom edge, snapped to the scale" do
      slot = place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path

      drag(edge("bottom"), at(@first, "11:40"))

      assert_css "a[data-update-url]", text: "10:00 - 11:45"
      assert_equal "11:45", slot.reload.ends_at.strftime("%H:%M")
    end

    test "takes in the next room with a slot's side edge" do
      slot = place("10:00", "11:00", @first, title: "開幕")
      visit admin_agenda_path

      drag(edge("end"), at(@second, "10:30"))

      assert_css "a[data-update-url][data-span='2']"
      assert_equal [ @first.id, @second.id ], Slot.find(slot.id).room_ids.sort
    end

    test "takes in the room before with a slot's other side edge" do
      slot = place("10:00", "11:00", @second, title: "開幕")
      visit admin_agenda_path

      drag(edge("start"), at(@first, "10:30"))

      assert_css "a[data-update-url][data-lane='0'][data-span='2']"
      assert_equal [ @first.id, @second.id ], Slot.find(slot.id).room_ids.sort
    end

    test "puts an unscheduled session into an empty slot" do
      slot = place("10:00", "11:00", @first)
      visit admin_agenda_path

      drag(tray_session, at(@first, "10:30"))

      assert_css "a[data-update-url]", text: "開幕演講"
      assert_equal sessions(:keynote), slot.reload.session
      assert_no_css "section[aria-label=待排議程] [data-session-id]"
    end

    test "opens a new slot's form for a session dropped on an empty place" do
      visit admin_agenda_path

      drag(tray_session, at(@second, "14:10"))

      within("dialog[open]", text: "新增時段") do
        assert_match(/\A14:00/, find_field("開始時間").value)
        assert_match(/\A14:30/, find_field("結束時間").value)
        assert_checked_field "R2"
        assert_equal sessions(:keynote).id.to_s, find_field("議程").value
      end
    end

    test "gives a slot's session back to the unscheduled ones and keeps the slot" do
      slot = place("10:00", "11:00", @first, session_id: sessions(:keynote).id)
      visit admin_agenda_path

      drag(at(@first, "10:30"), find("section[aria-label=待排議程]"))

      assert_css "section[aria-label=待排議程] [data-session-id='#{sessions(:keynote).id}']"
      assert_nil slot.reload.session
      assert Slot.exists?(slot.id)
    end

    test "keeps a slot holding no session when it is dropped on the unscheduled sessions" do
      slot = place("10:00", "11:00", @first, title: "午休")
      visit admin_agenda_path

      drag(at(@first, "10:30"), find("section[aria-label=待排議程]"))

      assert_css "a[data-update-url]:not([data-moving])", text: "10:00 - 11:00"
      assert_equal [ "10:00", "午休" ], Slot.find(slot.id).then { [ _1.starts_at.strftime("%H:%M"), _1.title ] }
    end

    test "shows what is dragged beside the pointer and where its session would go" do
      place("10:00", "11:00", @first, session_id: sessions(:keynote).id)
      visit admin_agenda_path
      tray = find("section[aria-label=待排議程]")
      pointer = tray.native.rect.then { |rect| [ rect.x + (rect.width / 2), rect.y + (rect.height / 2) ] }

      hold(at(@first, "10:30"), tray)

      assert_css "[data-agenda-editor-target=ghost]", text: "開幕演講"
      assert_css "section[aria-label=待排議程] p", text: "放開以移出議程"
      ghost = find("[data-agenda-editor-target=ghost]").native.rect
      assert_equal pointer.map { |at| at.floor + 12 }, [ ghost.x, ghost.y ].map(&:floor)
    end

    test "fades what is dragged where a drop would change nothing, and drops it there unchanged" do
      place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path

      hold(at(@first, "10:30"), find("main a", text: "新增時段"))

      assert_css "[data-agenda-editor-target=ghost][data-refused]", text: "報到"
      page.driver.browser.action.release.perform
      assert_no_css "[data-agenda-editor-target=ghost]"
      assert_css "a[data-update-url]:not([data-moving])", text: "10:00 - 11:00"
    end

    test "moves a room to the column its name is dropped on" do
      visit admin_agenda_path

      drag(header("R2"), header("R1"))

      assert_css "a[data-position-url]:first-of-type", text: "R2"
      assert_equal %w[R2 R1 Main\ Hall], Room.all.map(&:name)
    end

    test "opens the room's form with the reason when a move would split a slot" do
      place("10:00", "11:00", @first, @second, title: "開幕")
      visit admin_agenda_path

      drag(header("Main Hall"), header("R2"))

      assert_css "dialog[open]", text: /編輯場地.*會拆開跨場地的時段：開幕/m
      assert_equal %w[R1 R2 Main\ Hall], Room.all.map(&:name)
    end

    private

    def place(starts_at, ends_at, *rooms, **attributes)
      Slot.create!(day: @day, starts_at:, ends_at:, room_ids: rooms.map(&:id), **attributes)
    end

    # A point as WebDriver moves to it: an element, and an offset from its centre.
    def at(room, time)
      lane = find("[data-agenda-editor-target=lane][data-room-id='#{room.id}']", visible: :all)
      hour, minute = time.split(":").map(&:to_i)
      row = ((hour * 60) + minute - (9 * 60)) / 5
      [ lane, 0, (row * ROW) + (ROW / 2) - (lane.native.size.height / 2) ]
    end

    def edge(name) = find("a[data-update-url] [data-edge=#{name}]", visible: :all)

    def tray_session = find("section[aria-label=待排議程] [data-session-id='#{sessions(:keynote).id}']")

    def header(name) = find("a[data-position-url]", text: name)

    # Presses at one point and lets go at another, passing through a point on the way so a drag
    # that waits for the pointer to travel sees it move.
    def drag(from, to)
      hold(from, to)
      page.driver.browser.action.release.perform
    end

    def hold(from, to)
      start, finish = [ from, to ].map { |element, x = 0, y = 0| [ element.native, x, y ] }
      page.driver.browser.action.move_to(*start).click_and_hold.move_by(0, 8).move_to(*finish).perform
    end
  end
end
