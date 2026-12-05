# frozen_string_literal: true

module RuboCop
  module Cop
    module DesignSystem
      # Flags look classes in Ruby strings outside the `Ui::` Elements: type, colour, borders,
      # radius, shadow and rich text belong to the Element that owns the part, and the code around
      # it arranges Elements (docs/design-system.md#layouts). Removing a border a tag draws by
      # default adds no look. The Herb rule `design-system-layout-style` checks the same in ERB.
      #
      # @example
      #   # bad
      #   tag.div(class: "rounded-md bg-muted px-2")
      #
      #   # good
      #   render Ui::CardComponent.new(variant: :muted, class: "px-2")
      class ElementLook < Base
        include RangeHelp

        LOOK = /\A(?:[\w-]+:)*(?:text-(?:xs|sm|base|lg|[2-9]?xl)|font-(?:thin|light|normal|medium|semibold|bold|extrabold|black)|
                 text-[a-z]+(?:-[a-z]+)*-?foreground|text-(?:primary|link-hover|destructive)|bg-[a-z-]+|border(?:-.+)?|
                 rounded(?:-.+)?|shadow(?:-.+)?|prose(?:-.+)?|underline|antialiased)\z/x
        RESET = /\A(?:[\w-]+:)*border-(?:0|none)\z/

        def on_str(node)
          node.value.split.uniq.each do |name|
            next unless LOOK.match?(name) && !RESET.match?(name)

            add_offense(class_range(node, name), message: "`#{name}` styles a part outside its Element; render the `Ui::` Element that owns it.")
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
