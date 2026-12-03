# frozen_string_literal: true

require "test_helper"

module Admin
  class SidebarTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "opens the group of the current page and marks its item" do
      get admin_news_index_path

      assert_select "[data-open] > #news-submenu a[aria-current=page][href='#{admin_news_index_path}']", text: "列表"
      assert_select "#slider-submenu a[aria-current]", count: 0
      assert_select "[data-open] > #slider-submenu", count: 0
    end

    test "marks the list current on a record's page under it" do
      get edit_admin_news_path(news(:published))

      assert_select "#news-submenu a[aria-current=page]", text: "列表"
    end
  end
end
