# frozen_string_literal: true

ENV["RAILS_ENV"] ||= "test"

require "simplecov"

SimpleCov.enable_coverage :branch
# CI holds the suite to its coverage floors.
SimpleCov.minimum_coverage line: 95, branch: 85 if ENV["CI"]
SimpleCov.start("rails")

require_relative "../config/environment"
require "rails/test_help"

Rails.root.glob("test/support/**/*.rb").each { |f| require f }

# Blob fixtures upload their files from test/fixtures/files when the fixtures load.
ActiveStorage::FixtureSet.file_fixture_path = Rails.root.join("test/fixtures/files")

module ActiveSupport
  class TestCase
    fixtures :all

    include ActionDispatch::TestProcess::FixtureFile
    include Administrators
    include SectionStatuses

    # Every per-site record belongs to the site the request host names; tests run inside the main one.
    setup do
      ActsAsTenant.current_tenant = sites(:main)
      # Feature flags live in memory, so a test's toggles never reach another test.
      Flipper.instance = Flipper.new(Flipper::Adapters::Memory.new)
    end

    teardown do
      ActsAsTenant.current_tenant = nil
      I18n.locale = I18n.default_locale
    end
  end
end

module ActionDispatch
  class IntegrationTest
    include Devise::Test::IntegrationHelpers

    # Integration sessions default to www.example.com; the main site is served under its own domain.
    setup { host! TEST_SITE_DOMAIN }
  end
end
