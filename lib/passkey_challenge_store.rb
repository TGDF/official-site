# frozen_string_literal: true

# Keeps each passkey challenge in the session and lets it be answered once, within five minutes.
# The session is a cookie, so deleting a challenge from it does not stop an older copy of the
# cookie from bringing it back; the passkey's own last use, kept on the server, does.
class PasskeyChallengeStore
  LIFETIME = 5.minutes

  def initialize(request)
    @request = request
    @session = request.session
  end

  def write(purpose, challenge)
    @session[key(purpose)] = { "challenge" => challenge, "issued_at" => Time.current.to_f }
  end

  def pending?(purpose)
    @session[key(purpose)].present?
  end

  def consume(purpose)
    challenge, issued_at = @session.delete(key(purpose))&.values_at("challenge", "issued_at")
    return if challenge.nil?

    challenge if issued_at > LIFETIME.ago.to_f && issued_at > passkey_last_used_at
  end

  private

  def key(purpose) = "passkey_challenge_#{purpose}"

  # Zero for a passkey never used, and for one being registered.
  def passkey_last_used_at
    credential = Devise::Webauthn::PublicKeyCredentialParam.parse(@request.params[:public_key_credential])
    WebauthnCredential.find_by(external_id: credential&.dig("id"))&.last_used_at.to_f
  end
end
