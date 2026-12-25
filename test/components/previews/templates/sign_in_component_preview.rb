# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme admin
  # A page of the sign-in: a narrow card holding the title, its hint and one form.
  #
  # - Level: Template
  # - Used in: app/views/admin_users: sessions/new, passkeys/new, verifications/new and enrollments/show
  class SignInComponentPreview < ViewComponent::Preview
    # The sign-in with a passkey.
    def default
      render_with_template
    end
  end
end
