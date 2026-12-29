# frozen_string_literal: true

source "https://rubygems.org"

ruby "~> 4.0.0"

git_source(:github) do |repo_name|
  repo_name = "#{repo_name}/#{repo_name}" unless repo_name.include?("/")
  "https://github.com/#{repo_name}.git"
end

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem "rails", "~> 8.1.4"
# The original asset pipeline for Rails [https://github.com/rails/sprockets-rails]
gem "sprockets-rails"

# Use postgresql as the database for Active Record
gem "pg", ">= 0.18", "< 2.0"
# Use Puma as the app server
gem "puma", "~> 8.2"
# Use SCSS for stylesheets
# gem 'sassc-rails'
# See https://github.com/rails/execjs#readme for more supported runtimes
# gem 'therubyracer', platforms: :ruby

# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
# gem 'jbuilder', '~> 2.5'
# Use Redis adapter to run Action Cable in production
# gem 'redis', '~> 3.0'
# Use ActiveModel has_secure_password
# gem 'bcrypt', '~> 3.1.7'

# Config
# Settings read .env, so dotenv loads it first.
gem "dotenv-rails", groups: %i[development test]
gem "config"
gem "devise-i18n"
gem "rails-i18n"

# Multi-Tenancy
gem "acts_as_tenant"

# User
gem "devise"
# gem 'omniauth-facebook'

# Front End
gem "cssbundling-rails"
gem "friendly_id", "~> 5.7.0"
gem "jsbundling-rails"
gem "mobility", "~> 1.3"
gem "select2-rails"
gem "turbo-rails"
gem "view_component"
gem "lucide-rails"

# SEO
gem "meta-tags"

# Monitor
gem "sentry-rails"
gem "sentry-ruby"
gem "stackprof"

# Feature
gem "flipper-active_record"
gem "flipper-active_support_cache_store"
gem "flipper-ui"

# Agents
gem "mcp", "~> 1.14"
# Signs an agent in as an administrator, who approves it on the consent page.
gem "doorkeeper", "~> 6.0"
gem "doorkeeper-i18n", "~> 5.2"
# Action Text gains to_markdown in Rails 8.2; until then rich text converts through this.
gem "reverse_markdown", "~> 3.1"

# Utilities
# Action Mailer delivers through Amazon SES (SESv2) as the ECS task role.
gem "aws-actionmailer-ses", "~> 1.2"
gem "aws-sdk-s3", require: false
gem "gretel"
# Active Storage requires ruby-vips itself and tolerates a missing libvips, so the asset
# build still boots without libvips.
gem "image_processing", "~> 2.3"
gem "ruby-vips", "~> 2.3", require: false
gem "irb"
gem "liveness"
gem "oj"
gem "rack-attack"
gem "rack-utf8_sanitizer"
gem "store_attribute", "~> 2.3"

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

group :development, :test do
  gem "byebug", platforms: %i[mri windows]

  gem "i18n-tasks", "~> 1.2", require: false
  gem "simplecov", require: false

  gem "capybara", require: false
  gem "capybara-selenium", require: false

  gem "brakeman", require: false
  gem "bundler-audit", require: false
  gem "rubocop", "~> 1.93.0", require: false
  gem "rubocop-capybara", require: false
  gem "rubocop-performance", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "debug"
  gem "ruby-lsp"

  gem "lookbook"
  gem "web-console", ">= 3.3.0"

  gem "amazing_print"
end

group :test do
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[windows jruby]

gem "lexxy", "~> 1.0"

gem "devise-webauthn", "~> 0.6.0"
