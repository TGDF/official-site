# frozen_string_literal: true

# A year may hold several events, each with its own dates and place, such as an in-person forum and
# online sessions. A date still undecided is left empty, and so is the end of a one-day event.
class CreateSubEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :sub_events do |t|
      t.references :site, null: false, foreign_key: { on_delete: :cascade }
      t.jsonb :name, default: {}
      t.jsonb :location, default: {}
      t.date :starts_on
      t.date :ends_on
      t.integer :order, default: 0, null: false

      t.timestamps
    end
  end
end
