# frozen_string_literal: true

require "test_helper"

module Admin
  class DirectUploadsTest < ActionDispatch::IntegrationTest
    test "answers an admin with a signed blob id" do
      sign_in create(:admin_user)
      request_upload

      assert_equal "TGDF.png", ActiveStorage::Blob.find_signed(response.parsed_body["signed_id"]).filename.to_s
    end

    test "answers an admin with where to upload the file" do
      sign_in create(:admin_user)
      request_upload

      assert_predicate response.parsed_body.dig("direct_upload", "url"), :present?
    end

    test "refuses the upload when no one is signed in" do
      request_upload

      assert_response :unauthorized
    end

    test "creates no blob when no one is signed in" do
      assert_no_difference -> { ActiveStorage::Blob.count } do
        request_upload
      end
    end

    private

    def request_upload
      file = file_fixture("TGDF.png")
      post admin_direct_uploads_path, as: :json, params: {
        blob: {
          filename: "TGDF.png", content_type: "image/png", byte_size: file.size,
          checksum: OpenSSL::Digest::MD5.base64digest(file.read)
        }
      }
    end
  end
end
