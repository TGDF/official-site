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

  test "is translated when the translated language differs from the original language" do
    assert_equal true, Session.new(language: "ZH", translated_language: "EN").translated?
  end

  test "is not translated when the translated language matches the original language" do
    assert_equal false, Session.new(language: "ZH", translated_language: "ZH").translated?
  end

  test "is not translated when no translated language is set" do
    assert_equal false, Session.new(language: "ZH", translated_language: nil).translated?
  end

  test "destroys a session with tags" do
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
