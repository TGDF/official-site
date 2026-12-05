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

  test "moves to a column and closes up the rooms around it" do
    first, second, third = %w[A B C].map.with_index(1) { |name, order| Room.create!(name:, order:) }

    assert third.move_to(0)
    assert_equal [ third, first, second, rooms(:main_hall) ], Room.all.to_a

    assert third.move_to(2)
    assert_equal [ first, second, third, rooms(:main_hall) ], Room.all.to_a
  end

  test "refuses a move that splits a slot across rooms, naming it" do
    first, second = %w[A B].map.with_index(1) { |name, order| Room.create!(name:, order:) }
    Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ first.id, second.id ], title: "開幕")

    assert_not rooms(:main_hall).move_to(1)
    assert_includes rooms(:main_hall).errors[:order].first, "開幕"
    assert_equal [ first, second, rooms(:main_hall) ], Room.all.to_a
  end
end
