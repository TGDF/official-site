# frozen_string_literal: true

require "test_helper"

class SessionTest < ActiveSupport::TestCase
  test "requires a subject" do
    session = Session.new(subject: nil)

    assert_not session.valid?
    assert session.errors.added?(:subject, :blank)
  end

  test "requires a description" do
    session = Session.new(description: nil)

    assert_not session.valid?
    assert session.errors.added?(:description, :blank)
  end

  test "requires an end time once a begin time is given" do
    session = Session.new(begin_at: "16:30")

    assert_not session.valid?
    assert session.errors.added?(:end_at, :blank)
  end

  test "requires a begin time once an end time is given" do
    session = Session.new(end_at: "17:00")

    assert_not session.valid?
    assert session.errors.added?(:begin_at, :blank)
  end

  test "is translated when the translated language differs from the original language" do
    assert_equal true, Session.new(language: "ZH", translated_language: "EN").translated?
  end

  test "is not translated when the translated language matches the original language" do
    assert_equal false, Session.new(language: "ZH", translated_language: "ZH").translated?
  end

  test "is not translated when no translated language is set" do
    assert_equal false, Session.new(language: "ZH", translated_language: nil).translated?
  end

  test "keeps the clock time of a begin time with a date prefix" do
    assert_equal "16:30", Session.new(begin_at: "2026-07-16 16:30").begin_at
  end

  test "keeps the clock time of a begin time given as a full ISO datetime" do
    assert_equal "16:30", Session.new(begin_at: "2026-07-16T16:30:00").begin_at
  end

  test "keeps a begin time that is already a clock time" do
    assert_equal "16:30", Session.new(begin_at: "16:30").begin_at
  end

  test "stores a blank begin time as nil" do
    assert_nil Session.new(begin_at: "").begin_at
  end

  test "keeps a begin time holding no clock time untouched" do
    assert_equal "下午三點半", Session.new(begin_at: "下午三點半").begin_at
  end

  test "keeps the clock time of an end time with a date prefix" do
    assert_equal "17:00", Session.new(end_at: "2026-07-16 17:00").end_at
  end

  test "destroys an session with tags" do
    session = create_tagged_session

    assert session.destroy
  end

  test "keeps the tags of a destroyed session" do
    session = create_tagged_session

    assert_no_changes -> { @tag.reload.present? } do
      session.destroy
    end
  end

  test "removes the taggings of a destroyed session" do
    session = create_tagged_session

    assert_difference -> { SessionTagging.count }, -1 do
      session.destroy
    end
  end

  private

  def create_tagged_session
    session = sessions(:keynote)
    @tag = tags(:game_design)
    session.update!(tags: [ @tag ])
    session
  end
end
