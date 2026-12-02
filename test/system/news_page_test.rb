# frozen_string_literal: true

require "application_system_test_case"

class NewsPageTest < ApplicationSystemTestCase
  # Uploads from test/fixtures/files, as the Cucumber steps did.
  setup do
    author = create(:admin_user)
    News.create!(title: "Demo", content: "A news", slug: "demo", status: "published", author:, thumbnail: fixture_file_upload("TGDF.png"))
    News.create!(title: "Unpublished", content: "A news", slug: "unpublished", status: "draft", author:, thumbnail: fixture_file_upload("TGDF.png"))
  end

  test "lists the published news only" do
    visit_news

    assert_text "Demo"
    assert_no_text "Unpublished"
  end

  test "shows the content of a single news" do
    visit_news
    click_on "Demo"

    assert_text "Demo"
    assert_text "A news"
  end

  private

  def visit_news
    visit "/"
    within_main_menu { click_on "新聞" }
  end
end
