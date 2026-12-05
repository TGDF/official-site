# frozen_string_literal: true

# Looks load once per code reload. Outside development and test, a caller's stray look class passes
# instead of raising, so a page never fails over a class.
Rails.application.config.to_prepare do
  DesignSystem.root = Rails.root
  DesignSystem.strict = Rails.env.local?
  DesignSystem.reset!
end
