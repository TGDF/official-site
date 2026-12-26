# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class ManageSpeakersTest < ApplicationSystemTestCase
    setup { sign_in_as_admin }

    test "lists the speakers" do
      [
        [ "Speaker1", "speaker1", "Sr. Game Engineer" ],
        [ "Speaker2", "speaker2", "Sr. Game Designer" ],
        [ "Speaker3", "speaker3", "Producer" ],
        [ "Speaker4", "speaker4", "Artist" ],
        [ "Speaker5", "speaker5", "Designer" ]
      ].each.with_index(1) do |(name, slug, title), order|
        create_speaker(name:, slug:, title:, order:, description: "Awesome speaker")
      end

      visit_admin "列表", group: "講者"

      (1..5).each { |order| assert_css "tr td", text: "Speaker#{order}" }
    end

    test "shows when a speaker's first session runs, and who has none" do
      speaker = create_speaker(name: "Speaker1", slug: "speaker1", title: "Producer", order: 1, description: "Awesome speaker")
      later, first = %w[下午場 早場].map { |subject| Session.create!(subject:, description: "議程介紹", speakers: [ speaker ]) }
      { first => %w[09:00 10:00], later => %w[14:00 15:00] }.each do |session, (starts_at, ends_at)|
        Slot.create!(day: days(:day_one), starts_at:, ends_at:, room_ids: [ rooms(:main_hall).id ], session_id: session.id)
      end

      visit_admin "列表", group: "講者"

      within("tr", text: "Speaker1") { [ "Producer", "早場", "另有 1 場", "Day 1 09:00" ].each { assert_text it } }
      within("tr", text: "範例講者") { assert_text "尚無議程" }

      click_on_row "Speaker1", "編輯"
      click_on "下午場"

      assert_field "session_subject", with: "下午場"
    end

    test "edits a speaker" do
      create_speaker(name: "OldName", slug: "oldname", title: "Speaker", order: 1, description: "Old description")

      visit_admin "列表", group: "講者"
      click_on_row "OldName", "編輯"
      fill_in_form :speaker, name: "New speaker Name"
      submit_with "更新講者"

      assert_css "tr td", text: "New speaker Name"
    end

    test "destroys a speaker" do
      create_speaker(name: "ToDelete", slug: "todelete", title: "Speaker", order: 1, description: "Old description")

      visit_admin "列表", group: "講者"
      click_on_row "ToDelete", "刪除"

      assert_no_css "tr td", text: "ToDelete"
    end

    private

    def create_speaker(**attributes)
      Speaker.create!(**attributes, avatar: fixture_file_upload("TGDF.png"))
    end
  end
end
