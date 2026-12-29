# frozen_string_literal: true

# What Doorkeeper keeps while it signs agents in: one application for each kind of client, written from
# its metadata document, and the codes and tokens administrators have approved for it. The columns are
# those of Doorkeeper's own generators for its PKCE, resource indicator and metadata document features.
class CreateOauthTables < ActiveRecord::Migration[8.1]
  def change
    create_table :oauth_applications do |t|
      t.string :name, null: false
      t.string :uid, null: false, index: { unique: true }
      t.string :secret, null: false
      t.text :redirect_uri, null: false
      t.string :scopes, null: false, default: ""
      t.boolean :confidential, null: false, default: true
      t.datetime :client_id_metadata_materialized_at

      t.timestamps
    end

    create_table :oauth_access_grants do |t|
      t.references :resource_owner, null: false, foreign_key: { to_table: :admin_users }
      t.references :application, null: false, foreign_key: { to_table: :oauth_applications }
      t.references :access_token
      t.string :token, null: false, index: { unique: true }
      t.integer :expires_in, null: false
      t.text :redirect_uri, null: false
      t.string :scopes, null: false, default: ""
      t.string :code_challenge
      t.string :code_challenge_method
      t.text :resource
      t.datetime :created_at, null: false
      t.datetime :revoked_at
    end

    create_table :oauth_access_tokens do |t|
      t.references :resource_owner, null: false, foreign_key: { to_table: :admin_users }
      t.references :application, null: false, foreign_key: { to_table: :oauth_applications }
      t.string :token, null: false, index: { unique: true }
      t.string :refresh_token, index: { unique: true }
      t.string :previous_refresh_token, null: false, default: ""
      t.string :refresh_token_scopes
      t.datetime :refresh_token_revoked_at
      t.integer :expires_in
      t.string :scopes
      t.text :resource
      t.datetime :created_at, null: false
      t.datetime :revoked_at
    end
  end
end
