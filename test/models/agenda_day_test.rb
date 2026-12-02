# frozen_string_literal: true

require "test_helper"

class AgendaDayTest < ActiveSupport::TestCase
  test "requires a label" do
    [ "", nil ].each do |label|
      record = AgendaDay.new(label:)

      assert_not record.valid?
      assert record.errors.added?(:label, :blank)
    end
  end
end
