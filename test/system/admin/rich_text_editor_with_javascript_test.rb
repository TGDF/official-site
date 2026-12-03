# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class RichTextEditorWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in admin_users(:admin) }

    test "offers in the toolbar what the former editor offered" do
      visit new_admin_news_path

      %w[format bold italic link quote unordered-list ordered-list table image undo redo].each do |name|
        assert_selector toolbar, :button, name:
      end
    end

    test "leaves out of the toolbar formatting the former editor lacked" do
      visit new_admin_news_path

      %w[underline strikethrough divider code file highlight].each do |name|
        assert_no_selector toolbar, :button, name:
      end
    end

    test "stores an uploaded image as an attachment of the rich text" do
      news = news(:published)

      visit edit_admin_news_path(news)
      attach_file(file_fixture("TGDF.png")) { toolbar.find_button(name: "image").click }
      find("lexxy-editor#news_content figure img")
      assert_no_selector "lexxy-editor#news_content figure progress" # the upload has finished
      save_news

      assert_equal [ "TGDF.png" ], news.reload.content.embeds.map { |embed| embed.blob.filename.to_s }
    end

    test "keeps displaying images CKEditor inserted after a save" do
      legacy_html = '<p>舊內容</p><figure class="image"><img src="/uploads/image/file/1/legacy.png"></figure>'
      news = News.create!(title: "舊內容", slug: "legacy-content", content: legacy_html, status: "published",
                          author: admin_users(:admin), thumbnail: fixture_file_upload("TGDF.png"))

      visit edit_admin_news_path(news)
      find("lexxy-editor#news_content img", visible: :all) # the editor has loaded the content
      save_news
      visit news_path(id: news)

      assert_css 'img[src$="/uploads/image/file/1/legacy.png"]', visible: :all
    end

    private

    def toolbar
      find("lexxy-editor#news_content lexxy-toolbar")
    end

    def save_news
      click_on "更新新聞"
      assert_current_path admin_news_index_path
    end
  end
end
