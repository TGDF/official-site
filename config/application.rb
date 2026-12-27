# frozen_string_literal: true

require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
# require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Tgdf
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets rubocop tasks])
    # The design system's registry is read from these, so an edit reloads it like code.
    config.watchable_files.push(File.expand_path("design_system.json", __dir__),
                                File.expand_path("../app/assets/stylesheets/theme.css", __dir__))

    config.i18n.default_locale = :'zh-TW'
    config.i18n.fallbacks = true
    config.i18n.available_locales = %i[
      zh-TW
      en
    ]

    # Mail links to passkey pages, which live on the default domain (docs/admin-sign-in.md).
    config.action_mailer.default_url_options = { host: Settings.site.default_domain, protocol: "https" }

    # The edge proxies in front of the load balancer are trusted like the private network,
    # so the client IP is the visitor's rather than the edge's. Their ranges come from the
    # environment, never from code.
    config.action_dispatch.trusted_proxies = ActionDispatch::RemoteIp::TRUSTED_PROXIES +
      Settings.proxy.trusted_ranges.to_s.split(/[\s,]+/).compact_blank.map { IPAddr.new(it) }

    # An address no route knows answers with the year's own page.
    config.exceptions_app = ->(env) { ErrorPages.call(env) }

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # Don't generate system test files.
    config.generators do |g|
      g.system_tests = nil
      g.stylesheets false
      g.javascripts false
      g.helper false
      g.template_engine :erb
    end

    config.middleware.insert(0, Rack::UTF8Sanitizer)

    config.view_component.previews.default_layout = "preview"
  end
end
