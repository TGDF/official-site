# frozen_string_literal: true

# The admin opens only to an administrator holding a passkey, so a test's own administrator
# gets one; its key is never used, since tests sign in through Devise's helper.
module Administrators
  def create_administrator(email: "editor@example.com", **attributes)
    AdminUser.create!(email:, **attributes).tap do |admin|
      admin.passkeys.create!(name: "iPhone", external_id: "#{email}-passkey", public_key: "unused", sign_count: 0,
                             authentication_factor: :first_factor, discoverable: true, uv_initialized: true)
    end
  end
end
