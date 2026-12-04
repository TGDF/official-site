# frozen_string_literal: true

# The passkey user handle: random and never changed, so a device that registers
# again replaces its old passkey instead of keeping both.
class AddWebauthnIdToAdminUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :admin_users, :webauthn_id, :string
    add_index :admin_users, :webauthn_id, unique: true
  end
end
