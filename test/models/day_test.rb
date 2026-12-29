# frozen_string_literal: true

require "test_helper"

class AgendaDayTest < ActiveSupport::TestCase
  test "requires a label" do
    [ "", nil ].each do |label|
      record = Day.new(label:)

      assert_not record.valid?
      assert record.errors.added?(:label, :blank)
    end
  end

  test "schedules the days by date, whichever was edited last" do
    later = Day.create!(label: "Day 2", date: days(:day_one).date + 1)
    days(:day_one).update!(label: "First day")

    assert_equal [ days(:day_one), later ], Day.with_schedule.to_a
  end
end
