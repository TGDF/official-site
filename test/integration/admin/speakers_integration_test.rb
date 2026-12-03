# frozen_string_literal: true

require "test_helper"

module Admin
  class SpeakersIntegrationTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "lists the speakers" do
      assert_equal 200, get(admin_speakers_path)
    end

    test "offers a new form" do
      assert_equal 200, get(new_admin_speaker_path)
    end

    test "offers an edit form" do
      assert_equal 200, get(edit_admin_speaker_path(speakers(:speaker)))
    end

    test "stores the uploaded avatar" do
      post admin_speakers_path, params: { speaker: fields.merge(avatar: upload("aotoki.jpg")) }

      assert_equal "aotoki.jpg", Speaker.friendly.find("aotoki").avatar.filename.to_s
    end

    test "refuses a speaker without an avatar" do
      post admin_speakers_path, params: { speaker: fields }

      assert_response :unprocessable_content
    end

    test "replaces the avatar" do
      speaker = speakers(:speaker)
      patch admin_speaker_path(speaker), params: { speaker: { avatar: upload("new.jpg") } }

      assert_equal "new.jpg", speaker.reload.avatar.filename.to_s
    end

    test "refuses to remove the required avatar" do
      speaker = speakers(:speaker)
      patch admin_speaker_path(speaker), params: { speaker: { remove_avatar: "1" } }

      assert_predicate speaker.reload.avatar, :attached?
    end

    test "deletes a speaker" do
      speaker = speakers(:speaker)
      delete admin_speaker_path(speaker)

      assert_not Speaker.exists?(speaker.id)
    end

    private

    def fields
      { name: "Aotoki", slug: "aotoki", description: "<p>Hi</p>" }
    end

    def upload(filename)
      Rack::Test::UploadedFile.new(file_fixture("Aotoki.jpg"), "image/jpeg", original_filename: filename)
    end
  end
end
