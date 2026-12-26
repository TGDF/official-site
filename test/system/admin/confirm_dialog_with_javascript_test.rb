# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class ConfirmDialogWithJavaScriptTest < JavaScriptSystemTestCase
    OPEN = "[role=alertdialog][data-open]"

    setup { sign_in_as_admin }

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "keeps a row when the deletion is cancelled" do
      @tag_id = Tag.create!(name: "R101").id
      visit admin_tags_path

      ask_on_row "R101", "刪除"
      within_dialog { click_on "取消" }

      assert_no_css OPEN
      assert_css "tr td", text: "R101"
      assert Tag.exists?(id: @tag_id)
    end

    test "keeps a row when the dialog is dismissed with Escape" do
      @tag_id = Tag.create!(name: "R101").id
      visit admin_tags_path

      ask_on_row "R101", "刪除"
      find(OPEN).send_keys(:escape)

      assert_no_css OPEN
      assert Tag.exists?(id: @tag_id)
    end

    # An alert dialog asks for an answer, so a press outside it leaves it open.
    test "keeps a row and the question when the click lands outside the dialog" do
      @tag_id = Tag.create!(name: "R101").id
      visit admin_tags_path

      ask_on_row "R101", "刪除"
      page.driver.browser.action.move_to_location(5, 5).click.perform

      assert_css OPEN
      assert Tag.exists?(id: @tag_id)
    end

    test "names the dialog by its message and starts on cancel" do
      @tag_id = Tag.create!(name: "R101").id
      visit admin_tags_path

      ask_on_row "R101", "刪除"

      assert_equal "確定要刪除嗎？", evaluate_script("document.getElementById(document.querySelector('#{OPEN}').getAttribute('aria-labelledby')).textContent.trim()")
      assert_equal "取消", evaluate_script("document.activeElement.textContent.trim()")
    end

    test "deletes a row once confirmed with the pressed button's label" do
      @tag_id = Tag.create!(name: "R101").id
      visit admin_tags_path

      ask_on_row "R101", "刪除"
      within_dialog do
        assert_text "確定要刪除嗎？"
        click_on "刪除"
      end

      assert_no_css "tr td", text: "R101"
      assert_not Tag.exists?(id: @tag_id)
    end

    # Administrators are managed on a host no site owns.
    test "confirms a deactivation with its own label" do
      create_administrator
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
      visit admin_users_path

      ask_on_row "editor@example.com", "停用"
      within_dialog do
        assert_text "確定要停用這個管理員嗎？"
        click_on "停用"
      end

      within(:xpath, "//tr[td[normalize-space()='editor@example.com']]") { assert_button "恢復" }
      assert AdminUser.find_by!(email: "editor@example.com").deactivated?
    end

    private

    def ask_on_row(row_text, button)
      click_on_row row_text, button
      assert_css OPEN
    end

    def within_dialog(&) = within(OPEN, &)
  end
end
