# frozen_string_literal: true

# A synced passkey keeps its signature counter at zero, so a sign-in may change nothing on
# the row; this records each sign-in or passkey check so the owner can tell their passkeys apart.
class AddLastUsedAtToWebauthnCredentials < ActiveRecord::Migration[8.1]
  def change
    add_column :webauthn_credentials, :last_used_at, :datetime
  end
end
