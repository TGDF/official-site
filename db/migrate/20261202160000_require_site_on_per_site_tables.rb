# frozen_string_literal: true

# Every per-site row belongs to an existing site, and deleting a site takes its rows with it.
# Agenda tags are one vocabulary for every year, so they carry no site at all.
class RequireSiteOnPerSiteTables < ActiveRecord::Migration[8.1]
  PER_SITE_TABLES = %i[
    agenda_days agenda_times agendas agendas_speakers agendas_taggings
    blocks games menu_items news plans rooms sliders speakers sponsor_levels sponsors
  ].freeze

  def change
    PER_SITE_TABLES.each do |table|
      change_column_null table, :site_id, false
      add_foreign_key table, :sites, on_delete: :cascade
    end

    remove_reference :agenda_tags, :site, type: :bigint, index: true
  end
end
