# frozen_string_literal: true

# An agenda is the whole programme; one talk in it is a session. The day and tag
# tables follow, and agenda_times keeps its name until slots replace it.
class RenameAgendaTablesToSessions < ActiveRecord::Migration[8.1]
  def change
    rename_table :agendas, :sessions
    rename_table :agenda_days, :days
    rename_table :agenda_tags, :tags

    rename_table :agendas_speakers, :session_speakers
    rename_column :session_speakers, :agenda_id, :session_id

    rename_table :agendas_taggings, :session_taggings
    rename_column :session_taggings, :agenda_id, :session_id
    rename_column :session_taggings, :agenda_tag_id, :tag_id

    # Rich text finds its owner by class name.
    reversible do |direction|
      direction.up { execute "UPDATE action_text_rich_texts SET record_type = 'Session' WHERE record_type = 'Agenda'" }
      direction.down { execute "UPDATE action_text_rich_texts SET record_type = 'Agenda' WHERE record_type = 'Session'" }
    end
  end
end
