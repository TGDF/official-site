# frozen_string_literal: true

require "test_helper"

class ErrorPagesTest < ActionDispatch::IntegrationTest
  test "answers a section the year keeps closed in the year's own look" do
    sites(:main).update!(night_market_status: "closed")

    get "/night_market"

    assert_response :not_found
    assert_select "nav"
    assert_select "h1", text: "查無頁面"
    assert_select "a", text: "回首頁"
  end

  test "answers an address no route knows in the language its path names" do
    { "/nope" => [ "查無頁面", "/" ], "/en/nope" => [ "Page not found", "/en" ] }.each do |url, (title, home)|
      get_as_visitor url

      assert_response :not_found, url
      assert_select "h1", text: title
      assert_select "main a[href=?]", home
    end
  end

  test "leads from an unknown address to the home page in the other language" do
    get_as_visitor "/nope"

    assert_select "a[href=?]", "/en", text: "English"
  end

  test "answers with the static page where no year's page stands" do
    get_as_visitor "/admin/nope"
    assert_static_page

    host! "unknown.example.com"
    get_as_visitor "/nope"
    assert_static_page
  end

  test "gives an unknown address asked for as JSON no page" do
    get_as_visitor "/nope", headers: { "Accept" => "application/json" }

    assert_response :not_found
    assert_equal "application/json", response.media_type
  end

  private

  # A visitor sees the error page, where a developer gets the exception's details.
  def get_as_visitor(url, **)
    details = "action_dispatch.show_detailed_exceptions"
    kept = Rails.application.env_config[details]
    Rails.application.env_config[details] = false
    get(url, **)
  ensure
    Rails.application.env_config[details] = kept
  end

  def assert_static_page
    assert_response :not_found
    assert_select "nav", false
    assert_select "h1", text: "查無頁面"
  end
end
