# frozen_string_literal: true

module Admin
  # Active Storage's direct upload endpoint, open to signed-in admins only. The public
  # route stays closed (config/routes.rb); the rich text editor uploads through this one.
  class DirectUploadsController < ActiveStorage::DirectUploadsController
    before_action :authenticate_admin_user!
  end
end
