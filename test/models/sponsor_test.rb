# frozen_string_literal: true

require "test_helper"

class SponsorTest < ActiveSupport::TestCase
  test "belongs to a level" do
    level = sponsor_levels(:platinum)

    assert_equal level, Sponsor.new(level:).level

    sponsor = Sponsor.new(level: nil)
    assert_not sponsor.valid?
    assert_includes sponsor.errors[:level], sponsor.errors.generate_message(:level, :required)
  end

  test "requires a name" do
    sponsor = Sponsor.new(name: nil)

    assert_not sponsor.valid?
    assert sponsor.errors.added?(:name, :blank)
  end

  test "requires a logo" do
    sponsor = Sponsor.new(logo: nil)

    assert_not sponsor.valid?
    assert sponsor.errors.added?(:logo, :blank)
  end
end
