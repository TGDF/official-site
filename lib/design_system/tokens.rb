# frozen_string_literal: true

module DesignSystem
  # The tokens a stylesheet declares, read the way Tailwind reads `@theme`: a variable in a
  # namespace (`--spacing-4`) makes the utilities of that namespace (`p-4`, `gap-4`), and
  # an `@utility` rule makes its own name.
  class Tokens
    NAMESPACES = %w[color text font-weight font spacing container radius cut shadow z-index opacity border-width outline-width outline-offset text-decoration-thickness ease animate].freeze
    SIDE = "(?:-[xytrblse]|-[tb][lr]|-s[se]|-e[se])?"

    # Which namespaces a utility prefix reads. A prefix may read several: `text-*` is a colour or a type token.
    UTILITIES = [
      [ /\A(?:bg|text|border#{SIDE}|ring|outline|fill|stroke|placeholder|divide|decoration|caret|accent|cut-fill|corner-br|sweep-line|sweep|wipe|ribbon-corner|ribbon)-(.+)\z/, %w[color] ],
      [ /\Atext-(.+)\z/, %w[text] ],
      [ /\Afont-(.+)\z/, %w[font-weight font] ],
      [ /\A(?:(?:scroll-)?[pm][xytrblse]?|gap(?:-[xy])?|space-[xy]|inset(?:-[xy])?|top|right|bottom|left|start|end|h|size|min-h|max-h|(?:min-|max-)?(?:inline|block)|basis|translate-[xy])-(.+)\z/,
        %w[spacing] ],
      [ /\A(?:min-|max-)?w-(.+)\z/, %w[container spacing] ],
      [ /\Arounded#{SIDE}-(.+)\z/, %w[radius] ],
      [ /\A(?:cut-tl|cut-br|cut-bl|corner-tl|corner-size|slant-(?:band|picture)-(?:top|bottom|full)|cut)-(.+)\z/, %w[cut] ],
      [ /\Ashadow-(.+)\z/, %w[shadow] ],
      [ /\Az-(.+)\z/, %w[z-index] ],
      [ /\Aopacity-(.+)\z/, %w[opacity] ],
      [ /\Aborder#{SIDE}-(.+)\z/, %w[border-width] ],
      [ /\Aoutline-(.+)\z/, %w[outline-width] ],
      [ /\Aoutline-offset-(.+)\z/, %w[outline-offset] ],
      [ /\Adecoration-(.+)\z/, %w[text-decoration-thickness] ],
      [ /\Aease-(.+)\z/, %w[ease] ],
      [ /\Aanimate-(.+)\z/, %w[animate] ]
    ].freeze

    def self.parse(css)
      names = NAMESPACES.to_h do |namespace|
        declared = css.scan(/^\s*--#{namespace}-([a-z0-9-]+?):/).flatten.reject { it.include?("--") }
        # `--font-weight-semibold` is not the font `weight-semibold`.
        declared = declared.reject { |name| NAMESPACES.any? { "#{namespace}-#{name}".start_with?("#{it}-") && it.length > namespace.length } }
        [ namespace, declared.to_set ]
      end
      new(names, css.scan(/^@utility ([a-z0-9-]+) /).flatten.to_set)
    end

    attr_reader :names

    def initialize(names, utilities)
      @names = names
      @utilities = utilities
    end

    # Whether a bare utility (no variant, no `!`, no leading `-`) is made from a token.
    def utility?(bare) = @utilities.include?(bare) || behind(bare).any?

    # The tokens a bare utility reads, as `spacing-4` behind `gap-4`.
    def behind(bare)
      UTILITIES.flat_map do |pattern, namespaces|
        value = pattern.match(bare)&.[](1)
        value ? namespaces.select { @names.fetch(it).include?(value) }.map { "#{it}-#{value}" } : []
      end
    end
  end
end
