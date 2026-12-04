# frozen_string_literal: true

class CreateWebauthnCredentials < ActiveRecord::Migration[8.1]
  def change
    create_table :webauthn_credentials do |t|
      t.string :external_id, null: false
      t.string :name, null: false
      t.text :public_key, null: false
      t.integer :sign_count, limit: 8, null: false
      t.references :admin_user, null: false, foreign_key: true
      t.integer :authentication_factor, limit: 1, null: false
      t.boolean :discoverable, null: false, default: false
      t.boolean :uv_initialized, null: false, default: false

      t.timestamps
    end
    add_index :webauthn_credentials, :external_id, unique: true
  end
end
