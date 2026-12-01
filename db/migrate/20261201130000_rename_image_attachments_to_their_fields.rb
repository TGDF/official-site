# frozen_string_literal: true

# Attachments were named <field>_attachment while the image column of the same name
# was still in use. The column is now ignored, so each attachment takes the field's name.
class RenameImageAttachmentsToTheirFields < ActiveRecord::Migration[8.1]
  FIELDS = {
    "Site" => %w[logo figure],
    "Slider" => %w[image],
    "Sponsor" => %w[logo],
    "Speaker" => %w[avatar],
    "Game" => %w[thumbnail],
    "News" => %w[thumbnail]
  }.freeze

  def up
    rename_attachments { |field| [ "#{field}_attachment", field ] }
  end

  def down
    rename_attachments { |field| [ field, "#{field}_attachment" ] }
  end

  private

  def rename_attachments
    FIELDS.each do |record_type, fields|
      fields.each do |field|
        from, to = yield(field)
        execute <<~SQL.squish
          UPDATE active_storage_attachments
          SET name = #{quote(to)}
          WHERE record_type = #{quote(record_type)} AND name = #{quote(from)}
        SQL
      end
    end
  end

  def quote(value)
    connection.quote(value)
  end
end
