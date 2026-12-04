# frozen_string_literal: true

# A slot places a session, or a titled break, on a day for a time range and one
# or more adjacent rooms. Each slot_rooms row copies its slot's day and time so
# the database itself refuses two slots in one room at once; the copy follows
# the slot through the composite foreign key.
class CreateSlots < ActiveRecord::Migration[8.1]
  def change
    enable_extension "btree_gist"

    create_table :slots do |t|
      t.references :site, null: false, foreign_key: { on_delete: :cascade }
      t.references :day, null: false, foreign_key: true
      t.time :starts_at, null: false
      t.time :ends_at, null: false
      t.jsonb :title, default: {}, null: false
      t.timestamps

      t.check_constraint "ends_at > starts_at", name: "slots_ends_after_start"
      t.index %i[id day_id starts_at ends_at], unique: true, name: "index_slots_on_placement"
    end

    create_table :slot_rooms do |t|
      t.references :site, null: false, foreign_key: { on_delete: :cascade }
      t.bigint :slot_id, null: false
      t.references :room, null: false, foreign_key: true
      t.bigint :day_id, null: false
      t.time :starts_at, null: false
      t.time :ends_at, null: false
      t.timestamps

      t.index %i[slot_id room_id], unique: true
      t.exclusion_constraint "room_id WITH =, day_id WITH =, " \
                             "tsrange(date '2000-01-01' + starts_at, date '2000-01-01' + ends_at, '[)') WITH &&",
                             using: :gist, name: "slot_rooms_no_overlap"
    end
    add_foreign_key :slot_rooms, :slots, column: %i[slot_id day_id starts_at ends_at],
                                         primary_key: %i[id day_id starts_at ends_at],
                                         on_update: :cascade, on_delete: :cascade

    add_reference :sessions, :slot, foreign_key: { on_delete: :nullify }, index: { unique: true }

    add_index :rooms, %i[site_id order], unique: true
  end
end
