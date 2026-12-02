# frozen_string_literal: true

# Each request finds its site by host, so two sites on one domain would make that lookup ambiguous.
class MakeSiteDomainsUnique < ActiveRecord::Migration[8.1]
  def change
    remove_index :sites, :domain
    add_index :sites, :domain, unique: true
  end
end
