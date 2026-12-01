# frozen_string_literal: true

module Admin
  module RichTextHelper
    # A rich text editor for +field+ that uploads through the admin-only direct upload
    # endpoint, since Active Storage's public one is closed.
    def rich_textarea_for(form, field, **)
      form.rich_textarea(field, data: { direct_upload_url: admin_direct_uploads_url }, **)
    end
  end
end
