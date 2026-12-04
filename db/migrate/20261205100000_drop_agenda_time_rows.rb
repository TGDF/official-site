# frozen_string_literal: true

# Slots hold the whole schedule, so the time rows and the session's own place
# in them go. Reverting restores the shape only: the rows are gone.
class DropAgendaTimeRows < ActiveRecord::Migration[8.1]
  def change
    change_table :sessions, bulk: true do |t|
      t.remove_references :time, foreign_key: { to_table: :agenda_times }, index: true
      t.remove_references :room, foreign_key: true, index: true
      t.remove :begin_at, :end_at, type: :string
      t.remove :order, type: :integer, default: 0, null: false
    end

    drop_table :agenda_times do |t|
      t.string :label
      t.integer :order, default: 0, null: false
      t.timestamps precision: nil
      t.references :day, foreign_key: true
      t.boolean :single
      t.references :site, null: false, foreign_key: { on_delete: :cascade }
    end
  end
end
