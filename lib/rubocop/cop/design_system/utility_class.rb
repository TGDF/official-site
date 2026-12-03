# frozen_string_literal: true

module RuboCop
  module Cop
    module DesignSystem
      # Flags Tailwind classes in Ruby strings that bypass the design system's tokens
      # (docs/design-system.md): palette colours and arbitrary values.
      #
      # @example
      #   # bad
      #   "bg-blue-600 w-[20px]"
      #
      #   # good
      #   "bg-primary w-5"
      class UtilityClass < Base
        include RangeHelp

        HUES = %w[slate gray zinc neutral stone red orange amber yellow lime green emerald teal cyan sky blue
                  indigo violet purple fuchsia pink rose].join("|")
        COLOR_UTILITIES = "bg|text|border(?:-[xytrbl])?|ring|ring-offset|fill|stroke|from|via|to|divide|outline|" \
                          "placeholder|shadow|decoration|accent|caret"
        PALETTE = /\A(?:[\w-]+:)*-?(?:#{COLOR_UTILITIES})-(?:white|black|(?:#{HUES})-\d{2,3})(?:\/\d+)?\z/
        ARBITRARY = /\A(?:[\w-]+:)*-?[a-z][\w-]*-\[[^\]]+\]\z/

        def on_str(node)
          node.value.split.uniq.each do |name|
            message = if PALETTE.match?(name)
                        "`#{name}` names a palette colour; use a semantic token."
            elsif ARBITRARY.match?(name)
                        "`#{name}` uses an arbitrary value; use the Tailwind scale or a token."
            end
            add_offense(class_range(node, name), message:) if message
          end
        end

        private

        # Each class gets its own range, so several in one string are all reported.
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
