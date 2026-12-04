# frozen_string_literal: true

require "test_helper"

class BreakSessionsTest < ActiveSupport::TestCase
  setup do
    @time_id = ActiveRecord::Base.connection.select_value(<<~SQL.squish, "time row", [ sites(:main).id, days(:day_one).id ])
      INSERT INTO agenda_times (site_id, day_id, label, created_at, updated_at) VALUES ($1, $2, '12:00 - 13:30', now(), now()) RETURNING id
    SQL
  end

  test "removes a speakerless session the old time rows scheduled, with its description" do
    lunch = scheduled_session("午休")

    assert_equal({ "午休" => 1 }, BreakSessions.remove!)
    assert_not Session.unscoped.exists?(lunch.id)
    assert_not ActionText::RichText.exists?(record_type: "Session", record_id: lunch.id)
  end

  test "keeps a speakerless session the old time rows never scheduled" do
    waiting = Session.create!(subject: "待定議程", description: "<p>介紹</p>")

    BreakSessions.remove!

    assert Session.exists?(waiting.id)
  end

  test "keeps a scheduled session with a speaker" do
    talk = scheduled_session("演講")
    SessionSpeaker.create!(session: talk, speaker: speakers(:speaker))

    BreakSessions.remove!

    assert Session.exists?(talk.id)
  end

  test "keeps a break an admin has placed in a slot" do
    lunch = scheduled_session("午休")
    Slot.create!(day: days(:day_one), starts_at: "12:00", ends_at: "13:30", room_ids: [ rooms(:main_hall).id ], session_id: lunch.id)

    BreakSessions.remove!

    assert Session.exists?(lunch.id)
  end

  test "removes the breaks of every site with their tags" do
    other = Site.create!(name: "Next Year", domain: "next-year.example.localhost")
    lunch = ActsAsTenant.with_tenant(other) { scheduled_session("午休").tap { _1.tags << Tag.create!(name: "休息") } }

    BreakSessions.remove!

    ActsAsTenant.without_tenant do
      assert_not Session.exists?(lunch.id)
      assert_not SessionTagging.exists?(session_id: lunch.id)
    end
  end

  private

  def scheduled_session(subject)
    Session.create!(subject:, description: "<p>#{subject}</p>").tap { _1.update_columns(time_id: @time_id) }
  end
end
