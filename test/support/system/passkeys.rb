# frozen_string_literal: true

module System
  # A browser test's Chrome gets a virtual authenticator that holds passkeys for the
  # default domain and passes user verification, as a device with a fingerprint would.
  module Passkeys
    def self.included(test)
      test.teardown do
        Capybara.app_host = "http://#{TEST_SITE_DOMAIN}"
        WebAuthn.configuration.allowed_origins = [ Settings.site.default_origin ]
      end
    end

    def add_virtual_authenticator
      options = Selenium::WebDriver::VirtualAuthenticatorOptions.new(
        user_verification: true, user_verified: true, resident_key: true
      )
      page.driver.browser.add_virtual_authenticator(options)
    end

    # Puts a passkey for the administrator on the authenticator and records it, as
    # registering one on that device would. devise-webauthn's own helper fixes the relying
    # party to localhost, while ours is the default domain.
    def add_passkey(authenticator, admin, name: "MacBook")
      id = SecureRandom.random_bytes(16)
      key = OpenSSL::PKey.generate_key("ED25519")
      public_key = COSE::Key::OKP.from_pkey(OpenSSL::PKey.read(key.public_to_der)).tap { _1.alg = -8 }

      authenticator.add_credential(
        "credentialId" => Base64.urlsafe_encode64(id), "isResidentCredential" => true,
        "rpId" => Settings.site.default_domain, "privateKey" => Base64.urlsafe_encode64(key.private_to_der),
        "userHandle" => admin.ensure_webauthn_id!, "signCount" => 0
      )
      admin.passkeys.create!(name:, external_id: Base64.urlsafe_encode64(id, padding: false),
                             public_key: Base64.urlsafe_encode64(public_key.serialize), sign_count: 0,
                             authentication_factor: :first_factor, discoverable: true, uv_initialized: true)
    end

    # Passkey ceremonies run on the default domain only, at the port Capybara chose.
    def on_default_domain
      Capybara.app_host = "http://#{Settings.site.default_domain}"
      WebAuthn.configuration.allowed_origins = [ "http://#{Settings.site.default_domain}:#{Capybara.current_session.server.port}" ]
    end
  end
end
