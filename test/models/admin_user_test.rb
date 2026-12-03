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

  test "keeps a deactivated administrator from signing in" do
    admin = create_admin
    admin.deactivate

    assert_not admin.active_for_authentication?
    assert_equal :deactivated, admin.inactive_message
  end

  test "lets a reactivated administrator sign in again" do
    admin = create_admin(deactivated_at: Time.current)
    admin.reactivate

    assert admin.active_for_authentication?
  end

  test "refuses to deactivate the last active super admin" do
    assert_not admin_users(:admin).deactivate
    assert admin_users(:admin).errors.added?(:super_admin, :last_one_active)
  end

  test "refuses to demote the last active super admin" do
    assert_not admin_users(:admin).update(super_admin: false)
  end

  test "demotes a super admin while another stays active" do
    create_admin(super_admin: true)

    assert admin_users(:admin).update(super_admin: false)
  end

  test "does not count a deactivated super admin as the one kept" do
    create_admin(super_admin: true, deactivated_at: Time.current)

    assert_not admin_users(:admin).deactivate
  end

  private

  def create_admin(**attributes)
    AdminUser.create!(email: "editor@example.com", password: "Passw0rd$", **attributes)
  end
end
