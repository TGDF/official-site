# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  # The agenda editor: days as tabs, rooms as columns, and every form in a dialog over the grid.
  class AgendaEditorWithJavaScriptTest < JavaScriptSystemTestCase
    # A five-minute row is 0.75rem, 12px at the browser's default font size.
    ROW = 12

    setup do
      sign_in_as_admin
      # The browser keeps the time scale a test picked; each test starts from the default.
      execute_script("localStorage.clear()")
      page.current_window.resize_to(1400, 1800)
      @day = days(:day_one)
      @first, @second = [ 1, 2 ].map { |order| Room.create!(name: "R#{order}", order:) }
    end

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "edits a slot in a dialog and shows the change on the grid" do
      slot = Slot.create!(day: @day, starts_at: "10:00", ends_at: "11:00", room_ids: [ @first.id ], title: "午休")
      visit admin_agenda_path

      click_on "午休"
      within_dialog("編輯時段") { fill_in "標題", with: "午餐" }
      within_dialog("編輯時段") { click_on "更新時段" }

      assert_no_css "[role=dialog][data-open]"
      assert_css "a", text: "午餐"
      assert_text "已更新時段"
      assert_equal "午餐", slot.reload.title
      assert_current_path admin_agenda_path
    end

    test "closes a dialog on cancel and opens it again on the next click" do
      Slot.create!(day: @day, starts_at: "10:00", ends_at: "11:00", room_ids: [ @first.id ], title: "午休")
      visit admin_agenda_path

      click_on "午休"
      within_dialog("編輯時段") { click_on "取消" }
      assert_no_css "[role=dialog][data-open]"
      assert_current_path admin_agenda_path

      click_on "午休"
      assert_css "[role=dialog][data-open]", text: "編輯時段"
    end

    test "turns a drag over two rooms into a new slot snapped to the scale" do
      visit admin_agenda_path

      drag from: [ @first, "10:05" ], to: [ @second, "10:35" ]
      within_dialog("新增時段") do
        assert_match(/\A10:00/, find_field("開始時間").value)
        assert_match(/\A10:45/, find_field("結束時間").value)
        assert_equal [ @first.id, @second.id ].map(&:to_s), find("ui-checkbox-group").evaluate_script("this.value")
        fill_in "標題", with: "開幕"
        click_on "新增時段"
      end

      assert_no_css "[role=dialog][data-open]"
      assert_css "a", text: "開幕"
      assert_equal [ @first.id, @second.id ], Slot.last.room_ids.sort
    end

    test "keeps a room's name readable while the pointer is over it" do
      visit admin_agenda_path

      header = find("agenda-room", text: "R1")
      header.hover

      color, background = page.evaluate_script(<<~JS, header)
        ((style) => [style.color, style.backgroundColor])(getComputedStyle(arguments[0]))
      JS
      assert_not_equal color, background
    end

    test "marks the time a click would start at, and the range a drag covers until Escape" do
      visit admin_agenda_path

      lane = find("agenda-lane[value='#{@first.id}']", visible: :all)
      page.driver.browser.action.move_to(lane.native, 0, offset(lane, "10:20")).perform
      assert_css "agenda-hint:not([data-drawing])", text: "10:15"

      page.driver.browser.action.click_and_hold.move_to(lane.native, 0, offset(lane, "10:50")).perform
      assert_css "agenda-hint[data-drawing]", text: "10:15–11:00"
      page.driver.browser.action.send_keys(:escape).release.perform
      assert_no_css "[role=dialog][data-open]"
    end

    test "keeps the time scale picked and draws its lines" do
      visit admin_agenda_path
      assert_equal 36, visible_lines

      find("ui-segmented-control-item", exact_text: "5 分").click
      assert_equal 108, visible_lines

      visit admin_agenda_path
      assert_css "ui-segmented-control-item[data-checked]", exact_text: "5 分"
      assert_equal 108, visible_lines
    end

    test "keeps the time scale's fill in place when the page refreshes" do
      visit admin_agenda_path
      find("ui-segmented-control-indicator[data-visible]")
      page.execute_script("addEventListener('turbo:morph', () => document.body.dataset.refreshed = ''); Turbo.session.refresh(location.href)")
      assert_css "body[data-refreshed]"

      fill, checked = [ "ui-segmented-control-indicator", "ui-segmented-control-item[data-checked]" ].map do |part|
        page.evaluate_script("arguments[0].getBoundingClientRect().toJSON()", find(part)).slice("left", "width")
      end
      assert_in_delta checked["left"], fill["left"], 1
      assert_in_delta checked["width"], fill["width"], 1
    end

    test "moves between days with the arrow keys" do
      second = Day.create!(label: "Day 2", date: @day.date + 1)
      visit admin_agenda_path

      find("[role=tab][aria-selected=true]").send_keys(:right)

      assert_current_path admin_agenda_path(day: second.id)
      assert_equal "Day 2", page.evaluate_script("document.activeElement.textContent").split(" · ").first
    end

    test "adds, renames and deletes a day without leaving the editor" do
      visit admin_agenda_path

      within("main") { click_on "新增日期" }
      within_dialog("新增日期") do
        fill_in "顯示名稱", with: "Day 2"
        fill_in "日期", with: @day.date + 1
        click_on "新增日期"
      end
      assert_css "[role=tab]", text: "Day 2"

      click_on "Day 2"
      # The tab shows selected before its page arrives; the toolbar names the day once it has.
      assert_link "編輯此日", href: edit_admin_day_path(Day.find_by!(label: "Day 2"))
      click_on "編輯此日"
      within_dialog("編輯日期") do
        fill_in "顯示名稱", with: "第二天"
        click_on "更新日期"
      end
      assert_css "[role=tab][aria-selected=true]", text: "第二天"

      click_on "編輯此日"
      within_dialog("編輯日期") { click_on "刪除" }
      within("[role=alertdialog][data-open]") { click_on "刪除" }
      assert_no_css "[role=tab]", text: "第二天"
      assert_equal [ "Day 1" ], Day.pluck(:label)
    end

    test "adds, renames and deletes a room without leaving the editor" do
      visit admin_agenda_path

      find("main a[aria-label='新增場地']").click
      within_dialog("新增場地") do
        fill_in "名稱", with: "R3"
        click_on "新增場地"
      end
      assert_css "agenda-room", text: "R3"

      find("a[aria-label='編輯R3']").click
      within_dialog("編輯場地") do
        fill_in "名稱", with: "會議室"
        click_on "更新場地"
      end
      assert_css "agenda-room", text: "會議室"

      find("a[aria-label='編輯會議室']").click
      within_dialog("編輯場地") { click_on "刪除" }
      within("[role=alertdialog][data-open]") { click_on "刪除" }
      assert_no_css "agenda-room", text: "會議室"
      assert_not Room.exists?(name: "會議室")
    end

    private

    def within_dialog(title, &)
      within(find("[role=dialog][data-open]", text: title), &)
    end

    def visible_lines = all("[data-agenda-editor-target=line]").size

    # Presses on one room's lane at a time and lets go over another's.
    def drag(from:, to:)
      start, finish = [ from, to ].map do |room, time|
        lane = find("agenda-lane[value='#{room.id}']", visible: :all)
        [ lane.native, 0, offset(lane, time) ]
      end
      page.driver.browser.action.move_to(*start).click_and_hold.move_to(*finish).release.perform
    end

    # The middle of a time's five-minute row, from the point WebDriver measures the lane's offsets from.
    def offset(lane, time)
      hour, minute = time.split(":").map(&:to_i)
      row = ((hour * 60) + minute - (9 * 60)) / 5
      (row * ROW) + (ROW / 2) - centre_in_view(lane).floor
    end
  end
end
