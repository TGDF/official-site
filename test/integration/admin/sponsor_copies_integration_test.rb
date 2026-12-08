# frozen_string_literal: true

require "test_helper"

module Admin
  class SponsorCopiesIntegrationTest < ActionDispatch::IntegrationTest
    setup do
      sign_in admin_users(:admin)
      @source_site = sites(:other)
      @sponsor = ActsAsTenant.with_tenant(@source_site) do
        Sponsor.create!(name: "去年的夥伴", level: SponsorLevel.create!(name: "去年的等級"),
                        logo: Rack::Test::UploadedFile.new(file_fixture("TGDF.png"), "image/png"))
      end
    end

    test "lists the sponsors of the chosen year and this year's levels" do
      get new_admin_sponsor_copy_path(source_site_id: @source_site.id)

      assert_select "label", text: "去年的夥伴"
      assert_select "ui-select[name=level_id] ui-select-item", text: sponsor_levels(:platinum).name
      assert_select "ui-select[name=level_id] ui-select-item", text: "去年的等級", count: 0
    end

    test "copies the checked sponsors into the chosen level" do
      post admin_sponsor_copy_path, params: copy_params(level_id: sponsor_levels(:platinum).id)

      assert_redirected_to admin_sponsors_path
      assert_equal "已從「Other Site」複製 1 筆合作夥伴", flash[:notice]
      assert_equal sponsor_levels(:platinum), Sponsor.i18n.find_by!(name: "去年的夥伴").level
    end

    test "copies nothing without a level of this year" do
      assert_no_difference -> { Sponsor.count } do
        post admin_sponsor_copy_path, params: copy_params(level_id: @sponsor.level_id)
      end

      assert_response :unprocessable_content
    end

    private

    def copy_params(level_id:)
      { source_site_id: @source_site.id, sponsor_ids: [ @sponsor.id ], level_id: }
    end
  end
end
