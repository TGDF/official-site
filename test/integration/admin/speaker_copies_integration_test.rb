# frozen_string_literal: true

require "test_helper"

module Admin
  class SpeakerCopiesIntegrationTest < ActionDispatch::IntegrationTest
    setup do
      sign_in admin_users(:admin)
      @source_site = sites(:other)
    end

    test "lists the other years to copy from" do
      get new_admin_speaker_copy_path

      assert_select "ui-select[name=source_site_id] ui-select-item", text: "Other Site"
      assert_select "ui-select[name=source_site_id] ui-select-item", text: "Main Site", count: 0
    end

    test "lists the speakers of the chosen year" do
      in_source { create_speaker(name: "去年的講者", slug: "last-year") }

      get new_admin_speaker_copy_path(source_site_id: @source_site.id)

      assert_select "label", text: "去年的講者"
    end

    test "copies the checked speakers into this year" do
      speaker = in_source { create_speaker(name: "去年的講者", slug: "last-year") }

      post admin_speaker_copy_path, params: { source_site_id: @source_site.id, speaker_ids: [ speaker.id ] }

      assert_redirected_to admin_speakers_path
      assert_equal "已從「Other Site」複製 1 筆講者", flash[:notice]
      assert Speaker.exists?(slug: "last-year")
    end

    test "copies nothing and shows why when a slug is taken this year" do
      fresh = in_source { create_speaker(name: "新講者", slug: "fresh") }
      taken = in_source { create_speaker(name: "重複的講者", slug: speakers(:speaker).slug) }

      post admin_speaker_copy_path, params: { source_site_id: @source_site.id, speaker_ids: [ fresh.id, taken.id ] }

      assert_response :unprocessable_content
      assert_select "[role=alert]"
      assert_not Speaker.exists?(slug: "fresh")
    end

    test "refuses to copy from this year" do
      post admin_speaker_copy_path, params: { source_site_id: sites(:main).id, speaker_ids: [ speakers(:speaker).id ] }

      assert_response :not_found
    end

    private

    def in_source(&) = ActsAsTenant.with_tenant(@source_site, &)

    def create_speaker(name:, slug:)
      Speaker.create!(name:, slug:, description: "<p>簡介</p>",
                      avatar: Rack::Test::UploadedFile.new(file_fixture("Aotoki.jpg"), "image/jpeg"))
    end
  end
end
