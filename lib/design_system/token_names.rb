# frozen_string_literal: true

module DesignSystem
  # Whether a token's name is one of the allowed combinations. The registry's `tokens` lists the
  # words (`parts`) and how a namespace joins them (`names`), so a new role brings its `-foreground`
  # and `-hover` with it, and a name nobody agreed on is refused.
  class TokenNames
    def initialize(parts:, names:)
      words = parts.transform_values { |list| "(?:#{Array(list).join('|')})" }
      @patterns = names.transform_values do |shapes|
        /\A(?:#{shapes.map { |shape| shape.split('-').map { words.fetch(it) }.join('-') }.join('|')})\z/
      end
    end

    # The declared names no combination makes. A namespace without a rule passes.
    def offenses(tokens)
      tokens.names.flat_map do |namespace, names|
        pattern = @patterns[namespace]
        pattern ? names.reject { pattern.match?(it) }.map { "#{namespace}-#{it}" } : []
      end
    end
  end
end
