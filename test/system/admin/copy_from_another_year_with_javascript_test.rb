# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class CopyFromAnotherYearWithJavaScriptTest < JavaScriptSystemTestCase
    include System::Admin::SponsorData

    setup do
      sign_in_as_admin
      @source_site = sites(:other)
    end

    test "copies a speaker from another year" do
      ActsAsTenant.with_tenant(@source_site) do
        Speaker.create!(name: "去年的講者", slug: "last-year", description: "<p>簡介</p>",
                        avatar: fixture_file_upload("Aotoki.jpg"))
      end

      copy_from_source "講者", row: "去年的講者"

      assert_css "tr td", text: "去年的講者"
    end

    test "copies a sponsor from another year into one of this year's levels" do
      create_sponsor_levels "白金級"
      ActsAsTenant.with_tenant(@source_site) { create_sponsor "去年的夥伴", level: "去年的等級" }

      copy_from_source "合作夥伴", row: "去年的夥伴" do
        select_option "白金級", from: "level_id"
      end

      assert_css "tr", text: /去年的夥伴.*白金級/
    end

    private

    def copy_from_source(group, row:)
      visit_admin "從其他年份複製", group: group
      select_option @source_site.name, from: "source_site_id"
      submit_with "列出資料"
      check_label row
      yield if block_given?
      submit_with "複製"
    end
  end
end
