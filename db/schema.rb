# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_29_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "btree_gist"
  enable_extension "pg_catalog.plpgsql"

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.string "locale"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name", "locale"], name: "index_action_text_rich_texts_uniqueness", unique: true, nulls_not_distinct: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at", precision: nil
    t.datetime "remember_created_at", precision: nil
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at", precision: nil
    t.datetime "last_sign_in_at", precision: nil
    t.inet "current_sign_in_ip"
    t.inet "last_sign_in_ip"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "super_admin", default: false, null: false
    t.datetime "deactivated_at"
    t.string "webauthn_id"
    t.string "session_token"
    t.index ["email"], name: "index_admin_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
    t.index ["unlock_token"], name: "index_admin_users_on_unlock_token", unique: true
    t.index ["webauthn_id"], name: "index_admin_users_on_webauthn_id", unique: true
  end

  create_table "blocks", force: :cascade do |t|
    t.string "language", default: "zh-TW", null: false
    t.string "page", null: false
    t.string "component_type", default: "text", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "order", default: 0, null: false
    t.bigint "site_id", null: false
    t.index ["site_id"], name: "index_blocks_on_site_id"
  end

  create_table "days", force: :cascade do |t|
    t.string "label"
    t.date "date", default: -> { "now()" }, null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "site_id", null: false
    t.index ["site_id"], name: "index_days_on_site_id"
  end

  create_table "flipper_features", force: :cascade do |t|
    t.string "key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_flipper_features_on_key", unique: true
  end

  create_table "flipper_gates", force: :cascade do |t|
    t.string "feature_key", null: false
    t.string "key", null: false
    t.text "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["feature_key", "key", "value"], name: "index_flipper_gates_on_feature_key_and_key_and_value", unique: true
  end

  create_table "games", force: :cascade do |t|
    t.jsonb "name", default: {}, null: false
    t.jsonb "team", default: {}, null: false
    t.string "video"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "website"
    t.integer "order", default: 0
    t.string "type"
    t.bigint "site_id", null: false
    t.index ["site_id"], name: "index_games_on_site_id"
  end

  create_table "menu_items", force: :cascade do |t|
    t.string "menu_id"
    t.jsonb "name", default: {}
    t.jsonb "link", default: {}
    t.integer "position", default: 0, null: false
    t.boolean "visible", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "site_id", null: false
    t.index ["site_id"], name: "index_menu_items_on_site_id"
  end

  create_table "news", force: :cascade do |t|
    t.jsonb "title", default: {}, null: false
    t.string "author_type"
    t.bigint "author_id"
    t.string "slug", null: false
    t.integer "status", default: 0
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "site_id", null: false
    t.index ["author_type", "author_id"], name: "index_news_on_author_type_and_author_id"
    t.index ["site_id", "slug"], name: "index_news_on_site_id_and_slug", unique: true
    t.index ["status"], name: "index_news_on_status"
  end

  create_table "oauth_access_grants", force: :cascade do |t|
    t.bigint "resource_owner_id", null: false
    t.bigint "application_id", null: false
    t.bigint "access_token_id"
    t.string "token", null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.string "scopes", default: "", null: false
    t.string "code_challenge"
    t.string "code_challenge_method"
    t.text "resource"
    t.datetime "created_at", null: false
    t.datetime "revoked_at"
    t.index ["access_token_id"], name: "index_oauth_access_grants_on_access_token_id"
    t.index ["application_id"], name: "index_oauth_access_grants_on_application_id"
    t.index ["resource_owner_id"], name: "index_oauth_access_grants_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", force: :cascade do |t|
    t.bigint "resource_owner_id", null: false
    t.bigint "application_id", null: false
    t.string "token", null: false
    t.string "refresh_token"
    t.string "previous_refresh_token", default: "", null: false
    t.string "refresh_token_scopes"
    t.datetime "refresh_token_revoked_at"
    t.integer "expires_in"
    t.string "scopes"
    t.text "resource"
    t.datetime "created_at", null: false
    t.datetime "revoked_at"
    t.index ["application_id"], name: "index_oauth_access_tokens_on_application_id"
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true
    t.index ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", force: :cascade do |t|
    t.string "name", null: false
    t.string "uid", null: false
    t.string "secret", null: false
    t.text "redirect_uri", null: false
    t.string "scopes", default: "", null: false
    t.boolean "confidential", default: true, null: false
    t.datetime "client_id_metadata_materialized_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "plans", force: :cascade do |t|
    t.jsonb "name", default: {}
    t.jsonb "button_label", default: {}
    t.jsonb "button_target", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "site_id", null: false
    t.integer "order", default: 0, null: false
    t.index ["site_id"], name: "index_plans_on_site_id"
  end

  create_table "rooms", force: :cascade do |t|
    t.string "name"
    t.integer "order", default: 0, null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "site_id", null: false
    t.index ["site_id", "order"], name: "index_rooms_on_site_id_and_order", unique: true
  end

  create_table "session_speakers", force: :cascade do |t|
    t.bigint "session_id"
    t.bigint "speaker_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "site_id", null: false
    t.index ["session_id"], name: "index_session_speakers_on_session_id"
    t.index ["site_id"], name: "index_session_speakers_on_site_id"
    t.index ["speaker_id"], name: "index_session_speakers_on_speaker_id"
  end

  create_table "session_taggings", force: :cascade do |t|
    t.bigint "session_id"
    t.bigint "tag_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "site_id", null: false
    t.index ["site_id"], name: "index_session_taggings_on_site_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.jsonb "subject", default: {}
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "language"
    t.integer "translated_language"
    t.integer "translated_type"
    t.bigint "site_id", null: false
    t.bigint "slot_id"
    t.index ["site_id"], name: "index_sessions_on_site_id"
    t.index ["slot_id"], name: "index_sessions_on_slot_id", unique: true
  end

  create_table "sites", force: :cascade do |t|
    t.string "domain", null: false
    t.jsonb "name", default: {}
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.jsonb "options"
    t.index ["domain"], name: "index_sites_on_domain", unique: true
  end

  create_table "sliders", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "language", default: 0, null: false
    t.integer "page", default: 0, null: false
    t.integer "interval", default: 5000
    t.bigint "site_id", null: false
    t.index ["site_id"], name: "index_sliders_on_site_id"
  end

  create_table "slot_rooms", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.bigint "slot_id", null: false
    t.bigint "room_id", null: false
    t.bigint "day_id", null: false
    t.time "starts_at", null: false
    t.time "ends_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["room_id"], name: "index_slot_rooms_on_room_id"
    t.index ["site_id"], name: "index_slot_rooms_on_site_id"
    t.index ["slot_id", "room_id"], name: "index_slot_rooms_on_slot_id_and_room_id", unique: true
    t.exclusion_constraint "room_id WITH =, day_id WITH =, tsrange(('2000-01-01'::date + starts_at), ('2000-01-01'::date + ends_at), '[)'::text) WITH &&", using: :gist, name: "slot_rooms_no_overlap"
  end

  create_table "slots", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.bigint "day_id", null: false
    t.time "starts_at", null: false
    t.time "ends_at", null: false
    t.jsonb "title", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["day_id"], name: "index_slots_on_day_id"
    t.index ["id", "day_id", "starts_at", "ends_at"], name: "index_slots_on_placement", unique: true
    t.index ["site_id"], name: "index_slots_on_site_id"
    t.check_constraint "ends_at > starts_at", name: "slots_ends_after_start"
  end

  create_table "speakers", force: :cascade do |t|
    t.jsonb "name", default: {}
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.jsonb "title", default: {}
    t.integer "order", default: 0
    t.string "slug"
    t.bigint "site_id", null: false
    t.index ["site_id", "slug"], name: "index_speakers_on_site_id_and_slug", unique: true
  end

  create_table "sponsor_levels", force: :cascade do |t|
    t.jsonb "name", default: {}
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "order", default: 0
    t.bigint "site_id", null: false
  end

  create_table "sponsors", force: :cascade do |t|
    t.jsonb "name", default: {}
    t.string "url"
    t.bigint "level_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "order", default: 0
    t.bigint "site_id", null: false
    t.index ["level_id"], name: "index_sponsors_on_level_id"
    t.index ["site_id", "level_id"], name: "index_sponsors_on_site_id_and_level_id"
  end

  create_table "sub_events", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.jsonb "name", default: {}
    t.jsonb "location", default: {}
    t.date "starts_on"
    t.date "ends_on"
    t.integer "order", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["site_id"], name: "index_sub_events_on_site_id"
  end

  create_table "tags", force: :cascade do |t|
    t.jsonb "name", default: {}
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "webauthn_credentials", force: :cascade do |t|
    t.string "external_id", null: false
    t.string "name", null: false
    t.text "public_key", null: false
    t.bigint "sign_count", null: false
    t.bigint "admin_user_id", null: false
    t.integer "authentication_factor", limit: 2, null: false
    t.boolean "discoverable", default: false, null: false
    t.boolean "uv_initialized", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "last_used_at"
    t.index ["admin_user_id"], name: "index_webauthn_credentials_on_admin_user_id"
    t.index ["external_id"], name: "index_webauthn_credentials_on_external_id", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "blocks", "sites", on_delete: :cascade
  add_foreign_key "days", "sites", on_delete: :cascade
  add_foreign_key "games", "sites", on_delete: :cascade
  add_foreign_key "menu_items", "sites", on_delete: :cascade
  add_foreign_key "news", "sites", on_delete: :cascade
  add_foreign_key "oauth_access_grants", "admin_users", column: "resource_owner_id"
  add_foreign_key "oauth_access_grants", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_tokens", "admin_users", column: "resource_owner_id"
  add_foreign_key "oauth_access_tokens", "oauth_applications", column: "application_id"
  add_foreign_key "plans", "sites", on_delete: :cascade
  add_foreign_key "rooms", "sites", on_delete: :cascade
  add_foreign_key "session_speakers", "sessions"
  add_foreign_key "session_speakers", "sites", on_delete: :cascade
  add_foreign_key "session_speakers", "speakers"
  add_foreign_key "session_taggings", "sites", on_delete: :cascade
  add_foreign_key "sessions", "sites", on_delete: :cascade
  add_foreign_key "sessions", "slots", on_delete: :nullify
  add_foreign_key "sliders", "sites", on_delete: :cascade
  add_foreign_key "slot_rooms", "rooms"
  add_foreign_key "slot_rooms", "sites", on_delete: :cascade
  add_foreign_key "slot_rooms", "slots", column: ["slot_id", "day_id", "starts_at", "ends_at"], primary_key: ["id", "day_id", "starts_at", "ends_at"], on_update: :cascade, on_delete: :cascade
  add_foreign_key "slots", "days"
  add_foreign_key "slots", "sites", on_delete: :cascade
  add_foreign_key "speakers", "sites", on_delete: :cascade
  add_foreign_key "sponsor_levels", "sites", on_delete: :cascade
  add_foreign_key "sponsors", "sites", on_delete: :cascade
  add_foreign_key "sponsors", "sponsor_levels", column: "level_id"
  add_foreign_key "sub_events", "sites", on_delete: :cascade
  add_foreign_key "webauthn_credentials", "admin_users"
end
