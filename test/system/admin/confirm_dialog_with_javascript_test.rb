# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class ConfirmDialogWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_through_form }

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "keeps a row when the deletion is cancelled" do
      Room.create!(name: "R101")
      visit admin_rooms_path

      ask_on_row "R101", "刪除"
      within_dialog { click_on "取消" }

      assert_no_css "dialog[open]"
      assert_css "tr td", text: "R101"
      assert Room.exists?(name: "R101")
    end

    test "keeps a row when the dialog is dismissed with Escape" do
      Room.create!(name: "R101")
      visit admin_rooms_path

      ask_on_row "R101", "刪除"
      find("dialog[open]").send_keys(:escape)

      assert_no_css "dialog[open]"
      assert Room.exists?(name: "R101")
    end

    test "keeps a row when the click lands outside the dialog" do
      Room.create!(name: "R101")
      visit admin_rooms_path

      ask_on_row "R101", "刪除"
      page.driver.browser.action.move_to_location(5, 5).click.perform

      assert_no_css "dialog[open]"
      assert Room.exists?(name: "R101")
    end

    # The panel is the dialog element itself, so a click on its padding also targets the dialog.
    test "stays open when the click lands on the panel's padding" do
      Room.create!(name: "R101")
      visit admin_rooms_path

      ask_on_row "R101", "刪除"
      left, top = evaluate_script("(() => { const r = document.querySelector('dialog').getBoundingClientRect(); return [r.left, r.top] })()")
      page.driver.browser.action.move_to_location(left.ceil + 2, top.ceil + 2).click.perform

      assert_css "dialog[open]"
    end

    test "deletes a row once confirmed with the pressed button's label" do
      Room.create!(name: "R101")
      visit admin_rooms_path

      ask_on_row "R101", "刪除"
      within_dialog do
        assert_text "確定要刪除嗎？"
        click_on "刪除"
      end

      assert_no_css "tr td", text: "R101"
      assert_not Room.exists?(name: "R101")
    end

    # Administrators are managed on a host no site owns.
    test "confirms a deactivation with its own label" do
      AdminUser.create!(email: "editor@example.com", password: "Passw0rd$")
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
      visit admin_users_path

      ask_on_row "editor@example.com", "停用"
      within_dialog do
        assert_text "確定要停用這個管理員嗎？"
        click_on "停用"
      end

      within(:xpath, "//tr[td='editor@example.com']") { assert_button "恢復" }
      assert AdminUser.find_by!(email: "editor@example.com").deactivated?
    end

    private

    def ask_on_row(row_text, button)
      click_on_row row_text, button
      assert_css "dialog[open]"
    end

    def within_dialog(&) = within("dialog[open]", &)
  end
end
