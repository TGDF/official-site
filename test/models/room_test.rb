# frozen_string_literal: true

require "test_helper"

class RoomTest < ActiveSupport::TestCase
  test "requires a name" do
    [ "", nil ].each do |name|
      record = Room.new(name:)

      assert_not record.valid?
      assert record.errors.added?(:name, :blank)
    end
  end
end
