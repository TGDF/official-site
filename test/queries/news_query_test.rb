# frozen_string_literal: true

require "test_helper"

class NewsQueryTest < ActiveSupport::TestCase
  test "lists published news only" do
    assert_equal [ news(:published) ], NewsQuery.new.all.to_a
  end

  test "finds a published article by slug and never a draft" do
    assert_equal news(:published), NewsQuery.new.find("registration-opens")
    assert_nil NewsQuery.new.find("agenda-draft")
  end
end
