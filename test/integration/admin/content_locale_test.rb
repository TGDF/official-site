# frozen_string_literal: true

require "test_helper"

module Admin
  class ContentLocaleTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "remembers the content language an editor picks" do
      get new_admin_plan_path(resource_locale: "en")

      assert_equal "en", cookies[:resource_locale]
    end
  end
end
