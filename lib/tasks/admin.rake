# frozen_string_literal: true

namespace :admin do
  desc "Create a new admin user"
  task create: :environment do
    print "Email: "
    email = $stdin.gets.chomp
    print "Password: "
    password = $stdin.getpass
    print "Super admin? (y/N): "
    super_admin = $stdin.gets.to_s.strip.casecmp?("y")

    begin
      AdminUser.create!(email:, password:, super_admin:)
      puts "Create #{email} success!"
    rescue ActiveRecord::RecordInvalid => e
      puts ""
      puts "Create admin failed!"
      puts "Reasons:"
      e.record.errors.messages.each do |field, messages|
        puts "\t#{field.to_s.capitalize}"
        messages.each { |message| puts "\t\t* #{message}" }
      end
    end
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
