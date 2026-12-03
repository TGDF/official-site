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
    other_site = sites(:other)
    other = ActsAsTenant.with_tenant(other_site) { build_speaker(slug: speakers(:speaker).slug) }

    ActsAsTenant.with_tenant(other_site) do
      assert_nothing_raised { other.save! }
    end
  end

  test "refuses a duplicate slug within one site" do
    assert_not build_speaker(slug: speakers(:speaker).slug).valid?
  end

  private

  def build_speaker(slug:)
    Speaker.new(name: "另一位講者", slug:, description: "<p>簡介</p>", avatar: fixture_file_upload("Aotoki.jpg"))
  end
end
