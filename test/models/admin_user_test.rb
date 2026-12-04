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

  test "ties sessions to a token, so a reset signs the administrator out everywhere" do
    admin = create_administrator
    salt = admin.authenticatable_salt

    admin.reset_sign_in!

    assert_not_equal salt, admin.reload.authenticatable_salt
    assert_empty admin.passkeys
  end

  test "keeps the passkey user handle through a reset, so a device's passkey is replaced, not duplicated" do
    admin = create_administrator
    handle = admin.ensure_webauthn_id!

    admin.reset_sign_in!

    assert_equal handle, admin.reload.webauthn_id
  end

  test "finds an administrator by an enrollment link until it is used" do
    admin = create_admin
    token = admin.generate_token_for(:enrollment)
    assert_equal admin, AdminUser.find_by_token_for(:enrollment, token)

    admin.increment!(:sign_in_count)

    assert_nil AdminUser.find_by_token_for(:enrollment, token)
  end

  test "ends an enrollment link after a reset or a day" do
    admin = create_admin
    reset = admin.generate_token_for(:enrollment)
    admin.reset_sign_in!
    assert_nil AdminUser.find_by_token_for(:enrollment, reset)

    expired = admin.generate_token_for(:enrollment)
    travel 25.hours do
      assert_nil AdminUser.find_by_token_for(:enrollment, expired)
    end
  end

  private

  def create_admin(**attributes)
    AdminUser.create!(email: "editor@example.com", **attributes)
  end
end
