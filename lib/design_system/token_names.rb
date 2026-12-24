# frozen_string_literal: true

module DesignSystem
  # Whether a token's name is one of the allowed combinations. The registry's `tokens` lists the
  # words (`parts`) and how a namespace joins them (`names`), so a new role brings its `-foreground`
  # and `-hover` with it, and a name nobody agreed on is refused. `pending` holds the names from
  # before the rules; it only shrinks.
  class TokenNames
    def initialize(parts:, names:, pending: {})
      words = parts.transform_values { |list| "(?:#{Array(list).join('|')})" }
      @patterns = names.transform_values do |shapes|
        /\A(?:#{shapes.map { |shape| shape.split('-').map { words.fetch(it) }.join('-') }.join('|')})\z/
      end
      @pending = pending
    end

    # The declared names no combination makes. A namespace without a rule passes.
    def offenses(tokens)
      refused(tokens).reject { |namespace, name| pending?(namespace, name) }.map { it.join("-") }
    end

    # Pending names that are gone or follow the rules by now, so the list must drop them.
    def settled(tokens)
      @pending.flat_map { |namespace, names| names.map { [ namespace, it ] } }.-(refused(tokens)).map { it.join("-") }
    end

    private

    def refused(tokens)
      tokens.names.flat_map do |namespace, names|
        pattern = @patterns[namespace]
        pattern ? names.reject { pattern.match?(it) }.map { [ namespace, it ] } : []
      end
    end

    def pending?(namespace, name) = @pending.fetch(namespace, []).include?(name)
  end
end
