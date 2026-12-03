# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class ManageSpeakersTest < ApplicationSystemTestCase
    setup { sign_in_through_form }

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
