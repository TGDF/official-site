# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme admin
  # A page holding one form: on an admin page, the title as its h1, the locale switch above the
  # card and the form on it; centred, as the sign-in, the title inside a narrow card above the form.
  #
  # - Level: Template
  # - Used in: every admin new and edit page, app/views/admin/options and the sign-in pages in app/views/admin_users
  class FormComponentPreview < ViewComponent::Preview
    # An admin edit page of a translated record, with its locale switch.
    # @param layout select {{ DesignSystem.registry.values(:form_page, :layout) }}
    def default(layout: :page)
      render_with_template(locals: { layout: layout.to_sym })
    end

    # The sign-in: a centred narrow card holding the title and the passkey button.
    def centered
      render_with_template
    end
  end
end
