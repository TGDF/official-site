# frozen_string_literal: true

# An enrollment link reaches its administrator by mail, so no one else holds it on the way.
class AdminUserMailer < ApplicationMailer
  def enrollment(admin_user)
    @admin_user = admin_user
    @link = admin_user_enrollment_url(admin_user.generate_token_for(:enrollment))
    mail to: admin_user.email
  end
end
