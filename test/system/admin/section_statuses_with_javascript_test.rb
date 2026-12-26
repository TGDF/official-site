# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class SectionStatusesWithJavaScriptTest < JavaScriptSystemTestCase
    setup do
      sign_in admin_users(:admin)
      visit edit_admin_section_statuses_path
    end

    test "marks what changed until it is saved, then shows it to the public" do
      choose_status "講者", "關閉"

      assert_text "已改 1 項，尚未儲存"
      within(row("講者")) { assert_text "原本：公開" }

      choose_status "講者", "公開"
      assert_no_text "尚未儲存"
      assert_no_text "原本："

      choose_status "講者", "關閉"
      click_on "儲存"
      assert_selector "ui-toast", text: "已更新網站"
      assert_no_text "尚未儲存"
      visit speakers_path
      assert_no_text "範例講者"
    end

    test "fills every section in from a preset, saving nothing by itself" do
      click_on "只徵稿"

      assert_equal %w[徵稿 關閉 關閉 關閉 關閉 關閉 關閉 關閉], checked
      assert_text "已改 7 項，尚未儲存"
      assert_equal "open", sites(:main).reload.agenda_status

      click_on "全部公開"
      assert_equal %w[一般首頁 公開 公開 公開 公開 公開 公開 公開], checked
      assert_text "已改 1 項，尚未儲存"
    end

    test "leads to the form's page when entries open without one" do
      choose_status "議程", "徵稿"

      within(row("議程")) { click_on "前往設定" }
      assert_selector "h1", text: "徵稿設定"
      fill_in "徵稿表單網址", with: "https://form.example"
      click_on "儲存"
      assert_selector "ui-toast", text: "已更新網站"

      visit edit_admin_section_statuses_path
      choose_status "議程", "徵稿"
      assert_no_text "還沒有表單網址"
    end

    private

    def row(section) = find("ui-radio-group[aria-label=#{section}]").ancestor("tr")

    def choose_status(section, status)
      within("ui-radio-group[aria-label=#{section}]") { find("label", text: status, exact_text: true).click }
    end

    def checked = all("ui-radio-group label:has(ui-radio[data-checked])").map(&:text)
  end
end
