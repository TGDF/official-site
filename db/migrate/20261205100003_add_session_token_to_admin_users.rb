# frozen_string_literal: true

# Without passwords Devise has no salt to tie sessions to, so a reset could not end
# them. This token is that salt; replacing it signs the administrator out everywhere.
class AddSessionTokenToAdminUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :admin_users, :session_token, :string
  end
end
