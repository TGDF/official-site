# frozen_string_literal: true

require "test_helper"

class AgendaTimeTest < ActiveSupport::TestCase
  test "requires a label" do
    [ "", nil ].each do |label|
      record = AgendaTime.new(label:)

      assert_not record.valid?
      assert record.errors.added?(:label, :blank)
    end
  end
end
