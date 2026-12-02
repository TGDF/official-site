# frozen_string_literal: true

# Every site's rows live in public, so the schema each site once had holds nothing the app reads,
# and neither do the tables only the retired uploaders used. Their data survives only in the backup.
class DropTenantSchemasAndUploadTables < ActiveRecord::Migration[8.1]
  def up
    select_values("SELECT tenant_name FROM public.sites").each do |schema|
      execute "DROP SCHEMA IF EXISTS #{quote_table_name(schema)} CASCADE"
    end

    drop_table :partners
    drop_table :partner_types
    drop_table :attachments
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
