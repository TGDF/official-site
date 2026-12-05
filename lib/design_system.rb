# frozen_string_literal: true

# The design system's mechanism, without any design: `Registry` loads the named looks from
# `config/design_system.json` and the tokens from the theme, `Classifier` tells layout from looks,
# and the checks under lib/rubocop and .herb read the same two files.
module DesignSystem
  class << self
    attr_writer :root, :strict

    def registry = @registry ||= Registry.load(@root || File.expand_path("..", __dir__), strict: @strict != false)
    def reset! = @registry = nil
  end
end
