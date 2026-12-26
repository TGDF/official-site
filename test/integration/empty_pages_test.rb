# frozen_string_literal: true

require "test_helper"

# A new year opens its pages before their content is ready, so each says what is still to come.
class EmptyPagesTest < ActionDispatch::IntegrationTest
  PAGES = {
    "/news" => [ News, "目前還沒有消息" ],
    "/speakers" => [ Speaker, "講者名單尚未公布" ],
    "/agenda" => [ Day, "議程尚未公布" ],
    "/sponsors" => [ Sponsor, "合作夥伴尚未公布" ],
    "/indie_spaces" => [ Game, "展出遊戲尚未公布" ],
    "/night_market" => [ Game, "展出遊戲尚未公布" ]
  }.freeze

  setup { sites(:main).update!(night_market_status: "open") }

  PAGES.each do |path, (model, sentence)|
    test "says what is still to come on #{path} until it has content" do
      get path
      assert_select "[data-empty]", text: /#{sentence}/, count: 0

      model.destroy_all
      get path
      assert_select "main [data-empty]", text: /#{sentence}/, count: 1

      get "#{path}.md"
      assert_includes response.body, sentence
    end
  end

  test "leaves out the indie space's introduction until it has one" do
    get "/indie_spaces"
    assert_select "main article", text: "", count: 0
  end
end
