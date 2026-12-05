# frozen_string_literal: true

require "json"

module DesignSystem
  # The one place a look is defined. `config/design_system.json` names every look and the layout a
  # caller may add; the stylesheet names the tokens a look may use. Loading validates both, so a raw
  # value in a look fails at boot, and `look` refuses a name, slot or value nobody declared.
  class Registry
    Error = Class.new(StandardError)

    CONFIG = "config/design_system.json"
    THEME = "app/assets/stylesheets/theme.css"

    def self.load(root, strict: true)
      config = JSON.parse(File.read(File.join(root, CONFIG)))
      new(config, Tokens.parse(File.read(File.join(root, THEME))), strict:)
    end

    attr_reader :classifier

    def initialize(config, tokens, strict: true)
      @config = config
      @strict = strict
      @classifier = Classifier.new(**config.fetch("classes").transform_keys(&:to_sym), tokens:)
      @looks = config.fetch("looks").to_h { |name, spec| [ name, Look.new(name, spec, self) ] }
      @cache = {}
      validate!
    end

    def names = @looks.keys

    # The classes of a look's slot for the chosen axes, plus layout classes the caller adds.
    def look(name, slot = "root", extra: nil, **axes)
      built = @cache[[ name.to_s, slot.to_s, axes ]] ||= entry(name).call(slot, **axes)
      return Classes.new(built) if extra.to_s.strip.empty?

      Classes.new([ built, extra.is_a?(Classes) ? extra : layout(extra) ].join(" "))
    end

    # The values an axis of a look takes, for previews that offer them as choices.
    def values(name, axis) = entry(name).axes.fetch(axis.to_s) { raise Look::Error, "#{name} has no axis `#{axis}`" }.keys.map(&:to_sym)

    def fragment(name) = @config.fetch("fragments").fetch(name) { raise Error, "no fragment `@#{name}`" }

    # A caller's own classes may only arrange. In strict mode anything else raises, so a look cannot
    # be added outside the registry; otherwise it passes, so a page never breaks over a class.
    def layout(classes)
      list = classes.to_s.split
      looks = list.reject { @classifier.layout?(it) }
      raise Error, "#{looks.join(' ')} is not layout; name the look in #{CONFIG}" if @strict && looks.any?

      list.join(" ")
    end

    private

    def entry(name) = @looks.fetch(name.to_s) { raise Error, "no look `#{name}` in #{CONFIG}" }

    def validate!
      offenses = []
      strings = @looks.values.flat_map { |look| look.enum_for(:each_string).to_a }
      strings += @config.fetch("fragments").map { |name, part| [ "@#{name}", part ] }
      strings.each do |where, part|
        part.split.each do |name|
          next if name.start_with?("@") && @config.fetch("fragments").key?(name.delete_prefix("@"))

          offenses << "#{where}: `#{name}` is not a token, a look keyword or layout" unless @classifier.look?(name)
          offenses << "#{where}: a token also makes `#{name}`; rename the token" if @classifier.collides?(name)
        end
      end
      @looks.each_value do |look|
        look.slots.each { |slot| look.call(slot) }
      rescue Look::Error => e
        offenses << e.message unless e.message.include?(" needs ")
      end
      raise Error, "#{CONFIG}:\n#{offenses.join("\n")}" if offenses.any?
    end
  end
end
