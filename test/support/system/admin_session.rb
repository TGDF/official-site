# frozen_string_literal: true

module System
  # Opens the admin as a signed-in administrator. Passkey sign-in itself is tested on its own,
  # with a virtual authenticator.
  module AdminSession
    def sign_in_as_admin(admin = admin_users(:admin))
      sign_in admin
      visit admin_root_path
      admin
    end
  end
end
