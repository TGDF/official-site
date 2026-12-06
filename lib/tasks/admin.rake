# frozen_string_literal: true

namespace :admin do
  # Administrators sign in with passkeys, so a link to register the first one is how anyone
  # gets in: a new administrator, one who lost every device, and a deployment's first super admin.
  # The link is mailed, and printed too, as the console is where an undelivered link is recovered.
  send_enrollment_link = lambda do |admin|
    begin
      AdminUserMailer.enrollment(admin).deliver_now
      puts "Mailed a link to #{admin.email}"
    rescue *ApplicationMailer::DELIVERY_ERRORS => e
      puts "Could not mail #{admin.email}: #{e.message}"
    end
    puts "The link works once within 24 hours:"
    puts Rails.application.routes.url_helpers.admin_user_enrollment_url(admin.generate_token_for(:enrollment), **ActionMailer::Base.default_url_options)
  end

  desc "Create an admin user and print their enrollment link, e.g. rake 'admin:create[admin@example.com]'"
  task :create, [ :email ] => :environment do |_task, args|
    abort "Usage: rake 'admin:create[EMAIL]'" if args[:email].blank?

    admin = AdminUser.new(email: args[:email])
    abort "Create admin failed: #{admin.errors.full_messages.to_sentence}" unless admin.save

    puts "Created #{admin.email}"
    send_enrollment_link.call(admin)
  end

  desc "End an admin user's passkeys and sessions and print a new enrollment link, e.g. rake 'admin:enroll[admin@example.com]'"
  task :enroll, [ :email ] => :environment do |_task, args|
    abort "Usage: rake 'admin:enroll[EMAIL]'" if args[:email].blank?

    admin = AdminUser.find_by(email: args[:email])
    abort "No admin user has the email #{args[:email]}" if admin.nil?

    admin.reset_sign_in!
    puts "Reset #{admin.email}"
    send_enrollment_link.call(admin)
  end

  # Super admins manage administrators, sites and feature flags; a deployment starts with none,
  # so the first one is promoted from the console.
  desc "Make an existing admin user a super admin, e.g. rake 'admin:promote[admin@example.com]'"
  task :promote, [ :email ] => :environment do |_task, args|
    abort "Usage: rake 'admin:promote[EMAIL]'" if args[:email].blank?

    admin = AdminUser.find_by(email: args[:email])
    abort "No admin user has the email #{args[:email]}" if admin.nil?

    admin.update!(super_admin: true)
    puts "#{admin.email} is now a super admin"
  end
end
