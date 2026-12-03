# frozen_string_literal: true

require "test_helper"

class IndieSpacesTest < ActionDispatch::IntegrationTest
  test "sends visitors home while the indie space is closed" do
    sites(:main).update!(indie_space_disabled: true)
    get indie_spaces_path

    assert_redirected_to root_path
  end
end
