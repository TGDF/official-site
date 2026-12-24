# frozen_string_literal: true

module DesignSystem
  # One named look of the registry: the classes of each slot, and the axes that add to them.
  #
  #   "button": {
  #     "base": "items-center @focus",                       root slot; "@name" expands a fragment
  #     "slots": { "form": "inline-block" },                 other parts
  #     "variants": { "size": { "sm": "h-control-sm",        a value adds to the root slot,
  #                             "xl": { "root": "...", "form": "..." } } },   or to each slot it names
  #     "defaults": { "size": "md",                          a value,
  #                   "shape": { "by": "variant", "surface": ["raised"], "else": "square" } },   or one keyed by another axis
  #     "multiple": ["interactions"],                        axes that take a list of values
  #     "required": ["role"],                                axes a caller must choose
  #     "compound": [{ "when": { "size": "xl" }, "class": "..." }]
  #   }
  #
  # A part is a string or a list of strings and references ({ "ref": "surface", "variant": "floating" }),
  # so a slot can be another look with something added.
  class Look
    Error = Class.new(ArgumentError)

    attr_reader :name

    def initialize(name, spec, registry)
      @name = name
      @spec = spec
      @registry = registry
    end

    def slots = [ "root", *@spec.fetch("slots", {}).keys ].uniq
    def axes = @spec.fetch("variants", {})

    def call(slot = "root", **chosen)
      slot = slot.to_s
      raise Error, "#{@name} has no slot `#{slot}`" unless slots.include?(slot)

      values = resolve(chosen.transform_keys(&:to_s))
      parts = [ slot == "root" ? @spec["base"] : nil, @spec.dig("slots", slot) ]
      values.each do |axis, value|
        Array(value).each { parts << for_slot(axes.fetch(axis).fetch(value_key(it)), slot) }
      end
      @spec.fetch("compound", []).each do |rule|
        next unless rule.fetch("when").all? { |axis, value| Array(values[axis]).map { value_key(it) }.include?(value_key(value)) }

        parts << rule["class"] if rule.fetch("slot", "root") == slot
      end
      parts.flat_map { expand(it) }.compact.join(" ").squeeze(" ").strip
    end

    # Every class string the look writes, with where it sits, for the registry's validation.
    def each_string(&block)
      walk("#{@name}.base", @spec["base"], &block)
      @spec.fetch("slots", {}).each { |slot, part| walk("#{@name}.slots.#{slot}", part, &block) }
      axes.each do |axis, values|
        values.each { |value, part| walk("#{@name}.#{axis}.#{value}", part, &block) }
      end
      @spec.fetch("compound", []).each_with_index { |rule, index| walk("#{@name}.compound.#{index}", rule["class"], &block) }
    end

    private

    def resolve(chosen)
      chosen.each do |axis, value|
        raise Error, "#{@name} has no axis `#{axis}`" unless axes.key?(axis)

        list = Array(value)
        raise Error, "#{@name}.#{axis} takes one value" if list.size > 1 && !multiple?(axis)

        list.each do |item|
          raise Error, "#{@name}.#{axis} has no value `#{item}`" unless axes.fetch(axis).key?(value_key(item))
        end
      end
      defaults = @spec.fetch("defaults", {}).filter_map do |axis, default|
        [ axis, default_for(default, chosen) ] unless chosen.key?(axis)
      end
      values = defaults.to_h.merge(chosen)
      missing = @spec.fetch("required", []) - values.keys
      raise Error, "#{@name} needs #{missing.join(', ')}" if missing.any?

      values
    end

    def default_for(default, chosen)
      return default unless default.is_a?(Hash)

      by = default.fetch("by")
      key = value_key(chosen.fetch(by) { default_for(@spec.dig("defaults", by), chosen) })
      default.find { |value, keys| value != "by" && value != "else" && Array(keys).include?(key) }&.first || default.fetch("else")
    end

    def multiple?(axis) = @spec.fetch("multiple", []).include?(axis)
    def value_key(value) = value.to_s

    def for_slot(part, slot)
      return part.fetch(slot, nil) if part.is_a?(Hash)

      part if slot == "root"
    end

    def expand(part)
      case part
      when nil then nil
      when Array then part.map { expand(it) }
      when Hash then @registry.look(part.fetch("ref"), part.fetch("slot", "root"), **part.except("ref", "slot").transform_keys(&:to_sym))
      else part.split.map { it.start_with?("@") ? expand(@registry.fragment(it.delete_prefix("@"))) : it }
      end
    end

    def walk(where, part, &block)
      case part
      when nil then nil
      when Array then part.each { walk(where, it, &block) }
      when Hash then part.key?("ref") ? nil : part.each { |slot, inner| walk("#{where}.#{slot}", inner, &block) }
      else yield where, part
      end
    end
  end
end
