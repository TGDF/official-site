# frozen_string_literal: true

require "set"
require "json"
require_relative "../../../design_system/tokens"
require_relative "../../../design_system/classifier"

module RuboCop
  module Cop
    module DesignSystem
      # A class written in code may only arrange: every look is named in config/design_system.json and
      # reached through `look(...)` (docs/design-system.md#looks). The Herb rule
      # `design-system-layout-only` checks the same in ERB, with the same classifier data.
      #
      # @example
      #   # bad
      #   tag.div(class: "rounded-surface bg-muted p-part")
      #
      #   # good
      #   tag.div(class: look(:surface, variant: :muted, padding: :part, class: "hidden lg:block"))
      class LayoutOnly < Base
        include RangeHelp

        MSG = "`%<name>s` is not layout; name the look in config/design_system.json (docs/design-system.md#looks)."
        ROOT = File.expand_path("../../../..", __dir__)
        CLASSIFIER = ::DesignSystem::Classifier.new(
          **JSON.parse(File.read(File.join(ROOT, "config/design_system.json"))).fetch("classes").transform_keys(&:to_sym),
          tokens: ::DesignSystem::Tokens.parse(File.read(File.join(ROOT, "app/assets/stylesheets/theme.css")))
        )

        def on_pair(node)
          key = node.key
          return unless key.sym_type? && key.value == :class

          check(node.value)
        end

        def on_send(node)
          return unless node.method?(:class_names) || node.method?(:token_list)

          node.arguments.each { check(it) }
        end

        private

        def check(node)
          strings(node).each do |string|
            string.value.split.uniq.each do |name|
              add_offense(range_of(string, name), message: format(MSG, name:)) unless CLASSIFIER.layout?(name)
            end
          end
        end

        # Each class gets its own range, so every offending class in one string is reported.
        def range_of(string, name)
          start = string.source.index(name) or return string

          begin_pos = string.source_range.begin_pos + start
          range_between(begin_pos, begin_pos + name.length)
        end

        # The literal class text inside a value: strings, the literal parts of an interpolation, the
        # elements of an array and the keys of a conditional hash. A call such as `look(...)` is skipped.
        def strings(node)
          case node.type
          when :str then [ node ]
          when :dstr, :array, :begin then node.children.flat_map { strings(it) }
          when :hash then node.pairs.flat_map { strings(it.key) }
          else []
          end
        end
      end
    end
  end
end
