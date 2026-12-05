# frozen_string_literal: true

require_relative "foundation"

module RuboCop
  module Cop
    module DesignSystem
      # Flags look classes in Ruby strings that are not foundation roles: colour, type, shape,
      # elevation, layer, motion and spacing come from the theme's roles and the fixed scales
      # (docs/design-system.md#foundations). The Herb rule `design-system-foundation-role` checks ERB.
      #
      # @example
      #   # bad
      #   "text-sm rounded-md shadow-lg hover:bg-primary/90"
      #
      #   # good
      #   "text-label rounded-control shadow-floating hover:bg-primary-hover"
      class FoundationRole < Base
        include RangeHelp

        def on_str(node)
          node.value.split.uniq.each do |name|
            why = Foundation.offense(name) or next
            add_offense(class_range(node, name), message: "#{why} (docs/design-system.md#foundations).")
          end
        end

        private

        def class_range(node, name)
          start = node.source.index(name)
          return node unless start

          begin_pos = node.source_range.begin_pos + start
          range_between(begin_pos, begin_pos + name.length)
        end
      end
    end
  end
end
