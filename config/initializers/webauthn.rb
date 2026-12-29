# frozen_string_literal: true

# Passkeys belong to the default domain, so one passkey signs in to every year's host.
# Every ceremony runs on the default domain itself, which is the only allowed origin.
WebAuthn.configure do |config|
  config.rp_id = Settings.site.default_domain
  config.rp_name = "TGDF"
  config.allowed_origins = [ Settings.site.default_origin ]
end

Rails.application.config.to_prepare { Devise::Webauthn.challenge_store = PasskeyChallengeStore }
