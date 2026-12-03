# frozen_string_literal: true

require "test_helper"

class SiteHostsTest < ActionDispatch::IntegrationTest
  test "answers not found on a host no site owns" do
    host! "missing.example.localhost"

    assert_equal 404, get(root_path)
  end
end
