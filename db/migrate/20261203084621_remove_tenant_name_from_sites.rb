# frozen_string_literal: true

# The tenant name named each site's Apartment schema; sites are now told apart by domain.
class RemoveTenantNameFromSites < ActiveRecord::Migration[8.1]
  def change
    remove_index :sites, :tenant_name, name: "index_sites_on_tenant_name"
    remove_column :sites, :tenant_name, :string
  end
end
