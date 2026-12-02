# frozen_string_literal: true

require "test_helper"

module Admin
  class SponsorsIntegrationTest < ActionDispatch::IntegrationTest
    setup { sign_in create(:admin_user) }

    test "lists the sponsors" do
      assert_equal 200, get(admin_sponsors_path)
    end

    test "offers a new form" do
      assert_equal 200, get(new_admin_sponsor_path)
    end

    test "offers an edit form" do
      assert_equal 200, get(edit_admin_sponsor_path(create_sponsor))
    end

    test "stores the uploaded logo" do
      post admin_sponsors_path, params: { sponsor: { name: "Rayark", level_id: create(:sponsor_level).id, logo: upload("rayark.png") } }

      assert_equal "rayark.png", Sponsor.i18n.find_by!(name: "Rayark").logo.filename.to_s
    end

    test "refuses a sponsor without a logo" do
      post admin_sponsors_path, params: { sponsor: { name: "Rayark", level_id: create(:sponsor_level).id } }

      assert_response :unprocessable_content
    end

    test "replaces the logo" do
      sponsor = create_sponsor
      patch admin_sponsor_path(sponsor), params: { sponsor: { logo: upload("new.png") } }

      assert_equal "new.png", sponsor.reload.logo.filename.to_s
    end

    test "refuses to remove the required logo" do
      sponsor = create_sponsor
      patch admin_sponsor_path(sponsor), params: { sponsor: { remove_logo: "1" } }

      assert_predicate sponsor.reload.logo, :attached?
    end

    test "deletes a sponsor" do
      sponsor = create_sponsor
      delete admin_sponsor_path(sponsor)

      assert_not Sponsor.exists?(sponsor.id)
    end

    private

    def create_sponsor
      create(:sponsor, level: create(:sponsor_level))
    end

    def upload(filename)
      Rack::Test::UploadedFile.new(file_fixture("TGDF.png"), "image/png", original_filename: filename)
    end
  end
end
