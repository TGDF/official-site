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

      drag(at(@first, "10:40"), at(@second, "13:40"))

      assert_css "agenda-slot", text: "13:00–14:00"
      slot = Slot.find(slot.id)
      assert_equal [ "13:00", "14:00" ], [ slot.starts_at, slot.ends_at ].map { |time| time.strftime("%H:%M") }
      assert_equal [ @second.id ], slot.room_ids
      assert_equal sessions(:keynote), slot.session
    end

    test "scrolls the page instead of moving a slot touched on a phone" do
      slot = place("10:00", "11:00", @first, title: "報到")
      phone = { width: 390, height: 844, deviceScaleFactor: 1, mobile: true }
      browser = page.driver.browser
      browser.execute_cdp("Emulation.setDeviceMetricsOverride", **phone)
      browser.execute_cdp("Emulation.setTouchEmulationEnabled", enabled: true)
      visit admin_agenda_path
      execute_script("arguments[0].scrollIntoView({ block: 'center' })", find("agenda-slot"))
      top = -> { evaluate_script("document.querySelector('agenda-slot').getBoundingClientRect().top") }
      before = top.call

      swipe_up(find("agenda-slot"), 120)

      assert_operator top.call, :<, before - 50
      assert_equal "10:00", Slot.find(slot.id).starts_at.strftime("%H:%M")
    ensure
      browser&.execute_cdp("Emulation.setTouchEmulationEnabled", enabled: false)
      browser&.execute_cdp("Emulation.clearDeviceMetricsOverride")
    end

    test "moves a slot held by its session, with the session" do
      slot = place("10:00", "11:00", @first, session_id: sessions(:keynote).id)
      visit admin_agenda_path

      lane = find("agenda-lane[value='#{@first.id}']", visible: :all).native.size.width
      page.driver.browser.action.move_to(find("agenda-slot h3", text: "開幕演講").native)
          .click_and_hold.move_by(0, 8).move_by(lane, (36 * ROW) - 8).release.perform

      assert_css "agenda-slot[lane='1']", text: "13:00–14:00"
      slot = Slot.find(slot.id)
      assert_equal [ "13:00", [ @second.id ], sessions(:keynote) ], [ slot.starts_at.strftime("%H:%M"), slot.room_ids, slot.session ]
    end

    test "moves a slot a step without opening its form when the drag ends on it" do
      slot = place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path

      drag(at(@first, "10:30"), at(@first, "10:50"))

      assert_css "agenda-slot", text: "10:15–11:15"
      assert_no_css "[role=dialog][data-open]"
      assert_no_text "已更新時段"
      assert_equal "10:15", Slot.find(slot.id).starts_at.strftime("%H:%M")
    end

    test "opens a moved slot's form with the reason when another slot is there" do
      slot = place("10:00", "11:00", @first, title: "報到")
      place("13:00", "14:00", @second, title: "午休")
      visit admin_agenda_path

      drag(at(@first, "10:30"), at(@second, "13:30"))

      assert_css "[role=dialog][data-open]", text: /編輯時段.*衝突/m
      assert_equal "10:00", slot.reload.starts_at.strftime("%H:%M")
    end

    test "puts a slot back where it was with Escape" do
      slot = place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path

      hold(at(@first, "10:30"), at(@second, "13:30"))
      page.driver.browser.action.send_keys(:escape).release.perform

      assert_css "agenda-slot:not([data-resizing])", text: "10:00–11:00"
      assert_no_css "[role=dialog][data-open]"
      assert_equal [ "10:00", [ @first.id ] ], Slot.find(slot.id).then { [ _1.starts_at.strftime("%H:%M"), _1.room_ids ] }
    end

    test "moves a slot's end with its bottom edge, snapped to the scale" do
      slot = place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path

      drag(edge("s"), at(@first, "11:40"))

      assert_css "agenda-slot", text: "10:00–11:45"
      assert_equal "11:45", slot.reload.ends_at.strftime("%H:%M")
    end

    test "takes in the next room with a slot's side edge" do
      slot = place("10:00", "11:00", @first, title: "開幕")
      visit admin_agenda_path

      drag(edge("e"), at(@second, "10:30"))

      assert_css "agenda-slot[span='2']"
      assert_equal [ @first.id, @second.id ], Slot.find(slot.id).room_ids.sort
    end

    test "takes in the room before with a slot's other side edge" do
      slot = place("10:00", "11:00", @second, title: "開幕")
      visit admin_agenda_path

      drag(edge("w"), at(@first, "10:30"))

      assert_css "agenda-slot[lane='0'][span='2']"
      assert_equal [ @first.id, @second.id ], Slot.find(slot.id).room_ids.sort
    end

    test "puts an unscheduled session into an empty slot" do
      slot = place("10:00", "11:00", @first)
      visit admin_agenda_path

      drag(tray_session, at(@first, "10:40"))

      assert_css "agenda-slot[session='#{sessions(:keynote).id}']", text: "開幕演講"
      assert_equal sessions(:keynote), slot.reload.session
      assert_no_css "agenda-tray agenda-session"
    end

    test "opens a new slot's form for a session dropped on an empty place" do
      visit admin_agenda_path

      drag(tray_session, at(@second, "14:10"))

      within("[role=dialog][data-open]", text: "新增時段") do
        assert_match(/\A14:00/, find_field("開始時間").value)
        assert_match(/\A14:30/, find_field("結束時間").value)
        assert_equal [ @second.id.to_s ], find("ui-checkbox-group").evaluate_script("this.value")
        assert_equal sessions(:keynote).id.to_s, find("ui-select[name='slot[session_id]']", visible: :all).evaluate_script("this.value")
      end
    end

    test "gives a slot's session back to the unscheduled ones when the slot is dropped on them" do
      slot = place("10:00", "11:00", @first, session_id: sessions(:keynote).id)
      visit admin_agenda_path

      hold(find("agenda-slot", text: "開幕演講"), find("agenda-tray"))
      assert_css "agenda-tray[data-active] p", text: "放開以移出議程"
      page.driver.browser.action.release.perform

      assert_css "agenda-tray agenda-session[value='#{sessions(:keynote).id}']"
      slot = Slot.find(slot.id)
      assert_nil slot.session
      assert_equal [ "10:00", [ @first.id ] ], [ slot.starts_at.strftime("%H:%M"), slot.room_ids ]
    end

    test "changes nothing when an empty slot is dropped on the unscheduled ones" do
      slot = place("10:00", "11:00", @first, title: "報到")
      visit admin_agenda_path

      hold(find("agenda-slot", text: "報到"), find("agenda-tray"))
      assert_no_css "agenda-tray[data-active]"
      page.driver.browser.action.release.perform

      assert_css "agenda-slot:not([data-resizing])", text: "10:00–11:00"
      assert_no_css "[role=dialog][data-open]"
      assert_equal "10:00", Slot.find(slot.id).starts_at.strftime("%H:%M")
    end

    test "shows a copy of a carried session beside the pointer and leaves its place dashed" do
      place("10:00", "11:00", @first)
      visit admin_agenda_path

      hold(tray_session, at(@first, "10:30"))

      assert_css "[data-drag-preview]", text: "開幕演講"
      assert_css "agenda-session[data-dragging]", text: "開幕演講"
      page.driver.browser.action.release.perform
    end

    test "leaves a session where it was when it is dropped outside every list" do
      visit admin_agenda_path

      drag(tray_session, find("main a", text: "新增時段"))

      assert_css "agenda-tray agenda-session:not([data-dragging])", text: "開幕演講"
      assert_no_css "[role=dialog][data-open]"
      assert_nil sessions(:keynote).reload.slot
    end

    test "moves a room to the column its name is dropped on" do
      visit admin_agenda_path

      drag(header("R2"), header("R1"))

      assert_css "agenda-room:first-of-type", text: "R2"
      # The column moves as it is dropped, before the server has saved it.
      page.document.synchronize do
        names = Room.all.map(&:name)
        raise Capybara::ExpectationNotMet, "Rooms are saved as #{names}" unless names == %w[R2 R1 Main\ Hall]
      end
    end

    test "opens the room's form with the reason when a move would split a slot" do
      place("10:00", "11:00", @first, @second, title: "開幕")
      visit admin_agenda_path

      drag(header("Main Hall"), header("R2"))

      assert_css "[role=dialog][data-open]", text: /編輯場地.*會拆開跨場地的時段：開幕/m
      assert_equal %w[R1 R2 Main\ Hall], Room.all.map(&:name)
    end

    private

    def swipe_up(element, distance)
      x, y = evaluate_script("(({ x, y, width, height }) => [ x + width / 2, y + height / 2 ])(arguments[0].getBoundingClientRect())", element)
      touch = ->(type, *points) { page.driver.browser.execute_cdp("Input.dispatchTouchEvent", type:, touchPoints: points) }
      touch.call("touchStart", { x:, y: })
      1.upto(10) { |step| touch.call("touchMove", { x:, y: y - (distance * step / 10) }) }
      touch.call("touchEnd")
    end

    def place(starts_at, ends_at, *rooms, **attributes)
      Slot.create!(day: @day, starts_at:, ends_at:, room_ids: rooms.map(&:id), **attributes)
    end

    # A point as WebDriver moves to it: an element, and an offset from its centre in view.
    def at(room, time)
      lane = find("agenda-lane[value='#{room.id}']", visible: :all)
      hour, minute = time.split(":").map(&:to_i)
      row = ((hour * 60) + minute - (9 * 60)) / 5
      [ lane, 0, (row * ROW) + (ROW / 2) - centre_in_view(lane).floor ]
    end

    def edge(handle) = find("agenda-edge[value$=':#{handle}']", visible: :all)

    def tray_session = find("agenda-tray agenda-session[value='#{sessions(:keynote).id}']")

    def header(name) = find("agenda-room", text: name)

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
