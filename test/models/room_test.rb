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

  test "requires an order no other room of the year holds" do
    record = Room.new(name: "Side Hall", order: rooms(:main_hall).order)

    assert_not record.valid?
    assert record.errors.added?(:order, :taken, value: rooms(:main_hall).order)
  end

  test "allows the order another year's room holds" do
    ActsAsTenant.with_tenant(sites(:other)) do
      assert Room.new(name: "Other Hall", order: rooms(:main_hall).order).valid?
    end
  end
end
