# frozen_string_literal: true

require "test_helper"

class AdminUserMailerTest < ActionMailer::TestCase
  test "mails an administrator their enrollment link from the site's address" do
    admin = AdminUser.create!(email: "editor@example.com")

    mail = AdminUserMailer.enrollment(admin)

    assert_equal [ "editor@example.com" ], mail.to
    assert_equal [ Settings.mail.from ], mail.from
    assert_equal I18n.t("admin_user_mailer.enrollment.subject"), mail.subject
    link = mail.body.to_s[%r{\S+/admin/enrollments/\S+}]
    assert link.start_with?("http://#{Settings.site.default_domain}/")
    assert_equal admin, AdminUser.find_by_token_for(:enrollment, link.split("/").last)
  end
end
