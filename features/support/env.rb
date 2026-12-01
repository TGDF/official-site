# frozen_string_literal: true

# SimpleCov starts before cucumber/rails loads the app; eager loading under CI
# would otherwise load every file untracked.
require 'simplecov'

# CI judges each suite on its own run, as GitHub runs them in separate jobs.
if ENV['CI']
  SimpleCov.merging false
  SimpleCov.minimum_coverage 77
end
SimpleCov.start('rails') do
  # The consolidation tooling runs from rake tasks, never from a page, so no feature
  # can reach it; RSpec's floor covers it.
  add_filter 'lib/tenant_consolidation/'
end

require 'cucumber/rails'

ActionController::Base.allow_rescue = false
# DatabaseRewinder cleans after every scenario (support/apartment.rb), JavaScript or not.
Cucumber::Rails::Database.javascript_strategy = :none
