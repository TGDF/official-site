# frozen_string_literal: true

# Super admins manage administrators, sites and feature flags. An administrator is deactivated
# rather than deleted, so the news they wrote keep their author.
class AddSuperAdminAndDeactivatedAtToAdminUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :admin_users, :super_admin, :boolean, default: false, null: false
    add_column :admin_users, :deactivated_at, :datetime
  end
end
