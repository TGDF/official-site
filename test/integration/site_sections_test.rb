# frozen_string_literal: true

require "test_helper"

class SiteSectionsTest < ActionDispatch::IntegrationTest
  test "hides every section but the home page and the code of conduct while the year only calls for proposals" do
    sites(:main).update!(cfp_only_mode: true, night_market_enabled: true)

    %w[/news /news/registration-opens /speakers /speakers/sample-speaker /agenda /sponsors /indie_spaces
       /night_market].each do |path|
      [ path, "#{path}.md" ].each do |url|
        get url
        assert_response :not_found, url
      end
    end

    [ "/", "/index.md", "/code_of_conduct", "/code_of_conduct.md" ].each do |url|
      get url
      assert_response :success, url
    end
  end

  test "hides the indie space the year disables" do
    sites(:main).update!(indie_space_disabled: true)

    [ "/indie_spaces", "/indie_spaces.md" ].each do |url|
      get url
      assert_response :not_found, url
    end
  end

  test "hides the night market until the year enables it" do
    get "/night_market"
    assert_response :not_found

    sites(:main).update!(night_market_enabled: true)
    get "/night_market"
    assert_response :success
  end
end
