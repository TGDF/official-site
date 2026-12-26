# frozen_string_literal: true

require "test_helper"

class SubEventTest < ActiveSupport::TestCase
  test "writes a range of days as each language does" do
    event = SubEvent.new(starts_on: "2025-07-09", ends_on: "2025-07-10")

    assert_equal "7/9 – 7/10", event.period
    I18n.with_locale(:en) { assert_equal "Jul 9 – 10", event.period }
  end

  test "names both months of a range that crosses them" do
    event = SubEvent.new(starts_on: "2025-07-31", ends_on: "2025-08-02")

    I18n.with_locale(:en) { assert_equal "Jul 31 – Aug 2", event.period }
  end

  test "names both months of a range that ends in the same month of another year" do
    event = SubEvent.new(starts_on: "2025-07-31", ends_on: "2026-07-01")

    I18n.with_locale(:en) { assert_equal "Jul 31 – Jul 1", event.period }
  end

  test "writes one day once, whether or not its end is given" do
    [ nil, "2025-07-08" ].each do |ends_on|
      assert_equal "7/8", SubEvent.new(starts_on: "2025-07-08", ends_on:).period
    end
  end

  test "says the date is undecided without a start" do
    assert_equal "日期未定", SubEvent.new.period
  end

  test "refuses an end before the start" do
    event = SubEvent.new(name: "論壇", starts_on: "2025-07-10", ends_on: "2025-07-09")

    assert_not event.valid?
    assert_equal [ "結束日期不能早於開始日期" ], event.errors.full_messages
  end

  test "refuses an end without a start" do
    event = SubEvent.new(name: "論壇", ends_on: "2025-07-09")

    assert_not event.valid?
    assert event.errors.added?(:starts_on, :blank)
  end
end
