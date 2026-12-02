# frozen_string_literal: true

require "test_helper"

class SponsorLevelTest < ActiveSupport::TestCase
  test "requires a name" do
    record = SponsorLevel.new(name: nil)

    assert_not record.valid?
    assert record.errors.added?(:name, :blank)
  end
end
