# frozen_string_literal: true

require "test_helper"

class SpeakerTest < ActiveSupport::TestCase
  test "requires a name" do
    speaker = Speaker.new(name: nil)

    assert_not speaker.valid?
    assert speaker.errors.added?(:name, :blank)
  end

  test "requires a description" do
    speaker = Speaker.new(description: nil)

    assert_not speaker.valid?
    assert speaker.errors.added?(:description, :blank)
  end

  test "requires an avatar" do
    speaker = Speaker.new(avatar: nil)

    assert_not speaker.valid?
    assert speaker.errors.added?(:avatar, :blank)
  end

  # Each year is a site, so two years using the same speaker slug is normal and their
  # URLs are told apart by domain. The row is written, not merely validated: only a
  # write meets the database index.
  test "lets two sites use the same slug" do
    create(:speaker, slug: "shared-slug")
    other = ActsAsTenant.with_tenant(create(:site)) { build(:speaker, slug: "shared-slug") }

    ActsAsTenant.with_tenant(other.site) do
      assert_nothing_raised { other.save! }
    end
  end

  test "refuses a duplicate slug within one site" do
    create(:speaker, slug: "taken-slug")

    assert_not build(:speaker, slug: "taken-slug").valid?
  end
end
