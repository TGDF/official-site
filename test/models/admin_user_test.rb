# frozen_string_literal: true

require "test_helper"

class AdminUserTest < ActiveSupport::TestCase
  setup { @email = "admin@example.com" }

  test "uses the email account as the display name" do
    user = AdminUser.new(email: @email)

    assert_equal @email.split("@").first, user.display_name
  end

  test "generates a gravatar url" do
    hash = Digest::MD5.hexdigest(@email)
    user = AdminUser.new(email: @email)

    assert_includes user.avatar, hash
  end
end
