# frozen_string_literal: true

require "test_helper"

class EventsQueryTest < ActiveSupport::TestCase
  test "finds a year by its domain" do
    assert_equal sites(:main), EventsQuery.new.find(sites(:main).domain)
    assert_nil EventsQuery.new.find("unknown.example.localhost")
  end
end
