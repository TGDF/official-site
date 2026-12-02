# frozen_string_literal: true

require "test_helper"

# Uploads go through the server or, for the rich text editor, through the admin-only
# Admin::DirectUploadsController, so Active Storage's public direct-upload endpoint has no
# caller. Left open, it lets any visitor create a blob and receive its
# signed id, which a variation key copied from any public image turns into a request
# that makes the server process attacker-chosen content.
module ActiveStorage
  class DirectUploadsTest < ActionDispatch::IntegrationTest
    test "answers not found" do
      request_upload

      assert_response :not_found
    end

    test "creates no blob" do
      assert_no_difference -> { ActiveStorage::Blob.count } do
        request_upload
      end
    end

    private

    def request_upload
      post "/rails/active_storage/direct_uploads", as: :json, params: {
        blob: { filename: "avatar.png", byte_size: 6120, checksum: "aGVsbG8=", content_type: "image/png" }
      }
    end
  end
end
