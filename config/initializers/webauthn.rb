# frozen_string_literal: true

# Passkeys belong to the default domain, so one passkey signs in to every year's host.
# Every ceremony runs on the default domain itself, which is the only allowed origin.
WebAuthn.configure do |config|
  domain = Settings.site.default_domain
  config.rp_id = domain
  config.rp_name = "TGDF"
  config.allowed_origins = [ Rails.env.local? ? "http://#{domain}:#{ENV.fetch('PORT', 3000)}" : "https://#{domain}" ]
end

Rails.application.config.to_prepare { Devise::Webauthn.challenge_store = PasskeyChallengeStore }
