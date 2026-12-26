# frozen_string_literal: true

require "test_helper"

class NewsPagesTest < ActionDispatch::IntegrationTest
  test "shows a published article by its slug or its id" do
    get "/news/registration-opens"
    assert_response :success

    get "/news/#{news(:published).id}.md"
    assert_includes response.body, "# 報名開始"
  end

  test "leaves out the latest news when there is no other to read" do
    get "/news/registration-opens"

    assert_select "aside", count: 0
  end

  test "keeps a draft off the front in HTML and Markdown" do
    [ "/news/agenda-draft", "/news/agenda-draft.md", "/news/#{news(:draft).id}" ].each do |path|
      get path

      assert_response :not_found, path
    end
  end
end
