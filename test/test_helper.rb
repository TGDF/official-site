# frozen_string_literal: true

ENV["RAILS_ENV"] ||= "test"

require "simplecov"

# rspec-rails is loaded too, so name the suite; CI judges each suite on its own run.
SimpleCov.command_name("Minitest")
SimpleCov.merging false if ENV["CI"]
SimpleCov.start("rails")

require_relative "../config/environment"
require "rails/test_help"

Rails.root.glob("test/support/**/*.rb").each { |f| require f }

module ActiveSupport
  class TestCase
    fixtures :all

    include FactoryBot::Syntax::Methods

    # Every per-site record belongs to the site the request host names; tests run inside the main one.
    setup { ActsAsTenant.current_tenant = sites(:main) }
    teardown { ActsAsTenant.current_tenant = nil }
  end
end
