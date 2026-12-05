# frozen_string_literal: true

require "json"

module RuboCop
  module Cop
    module DesignSystem
      # The foundation roles markup may use (docs/design-system.md#foundations): roles come from the
      # theme, fixed scales and the atom list from config/design_system.json, so the docs, the theme
      # and the checks name one set. .herb/foundation.mjs mirrors this for ERB.
      module Foundation
        ROOT = File.expand_path("../../../..", __dir__)
        THEME = File.read(File.join(ROOT, "app/assets/stylesheets/theme.css"))
        CONFIG = JSON.parse(File.read(File.join(ROOT, "config/design_system.json")))

        def self.declared(prefix) = THEME.scan(/^\s*--#{prefix}-([a-z-]+?):/).flatten.reject { it.include?("--") }
        def self.utilities(prefix) = THEME.scan(/^@utility #{prefix}-([a-z]+)/).flatten

        ATOMS = CONFIG.fetch("atoms").map { "app/components/ui/#{it}_component." }.freeze
        ROLES = {
          colour: declared("color") + %w[transparent current inherit],
          type: declared("text"),
          shape: declared("radius") + %w[none full],
          elevation: declared("shadow") + %w[none],
          ease: declared("ease"),
          layer: utilities("z"),
          duration: utilities("duration")
        }.freeze
        SCALE = CONFIG.fetch("scales").transform_keys(&:to_sym).freeze

        VARIANTS = /\A(?:[^:\s]+:)*!?-?/
        SIZE = /\A(?:xs|sm|base|lg|[2-9]?xl)\z/
        NOT_COLOUR = /\A(?:text-(?:left|center|right|justify|start|end|wrap|nowrap|balance|pretty|ellipsis|clip)|
          bg-(?:none|fixed|local|scroll|cover|contain|auto|center|top|bottom|left|right|no-repeat|repeat\S*|clip-\S+|origin-\S+|linear-\S+|radial\S*|conic\S*|blend-\S+)|
          border(?:-[xytrblse])?(?:-\d+)?|border-(?:solid|dashed|dotted|double|hidden|none|collapse|separate|spacing-\S+)|
          ring(?:-\d+)?|ring-inset|ring-offset-\d+|outline(?:-\d+)?|outline-(?:none|hidden|solid|dashed|dotted|double|offset-\d+)|
          divide-[xy](?:-\d+|-reverse)?|decoration-(?:solid|double|dotted|dashed|wavy|auto|from-font|clone|slice|\d+)|(?:fill|stroke)-(?:none|\d+)|(?:from|via|to)-\d+%)\z/x
        COLOUR = /\A(?:bg|text|border(?:-[xytrblse])?|ring(?:-offset)?|outline|fill|stroke|divide|placeholder|decoration|accent|caret|from|via|to)-(.+)\z/
        RULES = [
          [ /\Atext-(.+)\z/, ->(v) { "a size; use a type role (#{ROLES[:type].join(', ')})" if SIZE.match?(v) } ],
          [ /\Afont-(thin|extralight|light|normal|medium|semibold|bold|extrabold|black)\z/,
           ->(v) { "emphasis uses `font-medium` or `font-semibold` only" unless SCALE[:weight].include?(v) } ],
          [ /\Arounded(?:-(?:t|r|b|l|s|e|tl|tr|br|bl|ss|se|es|ee))?(?:-(.+))?\z/,
           ->(v) { "use a shape role (#{ROLES[:shape].join(', ')})" unless ROLES[:shape].include?(v) } ],
          [ /\Ashadow(?:-(.+))?\z/, ->(v) { "use an elevation role (#{ROLES[:elevation].join(', ')})" unless ROLES[:elevation].include?(v) } ],
          [ /\Az-(.+)\z/, ->(v) { "use a layer role (#{ROLES[:layer].join(', ')})" unless ROLES[:layer].include?(v) } ],
          [ /\Aduration-(.+)\z/, ->(v) { "use `duration-base`" unless ROLES[:duration].include?(v) } ],
          [ /\Aease-(.+)\z/, ->(v) { "use `ease-base`" unless ROLES[:ease].include?(v) } ],
          [ /\Aopacity-(.+)\z/, ->(v) { "use `opacity-50` for a disabled or carried part" unless SCALE[:opacity].include?(v) } ],
          [ /\Aborder(?:-[xytrblse])?-(\d+)\z/, ->(v) { "a border is 1px, or 2px for the mark of the item in use" unless SCALE[:border].include?(v) } ],
          [ /\A(?:p[xytrblse]?|m[xytrblse]?|gap(?:-[xy])?|space-[xy])-(.+)\z/,
           ->(v) { "use a spacing step (#{SCALE[:spacing].first(11).join(', ')})" unless SCALE[:spacing].include?(v) } ]
        ].freeze

        # Why a class is not a foundation role, or nil when it is one or is not a look at all.
        def self.offense(name)
          bare = name.sub(VARIANTS, "")
          return if bare.include?("[")

          base, alpha = bare.split("/", 2)
          colour = COLOUR.match(base)
          if colour && !NOT_COLOUR.match?(base) && !(base.start_with?("text-") && (ROLES[:type].include?(colour[1]) || SIZE.match?(colour[1])))
            return "`#{name}` is not a colour role" unless ROLES[:colour].include?(colour[1])
            return "`#{name}` adds an opacity; use a derived role such as `-hover`" if alpha

            return
          end
          RULES.each do |pattern, check|
            match = pattern.match(base) or next
            why = check.(match[1])
            return why && "`#{name}`: #{why}"
          end
          nil
        end

        def self.atom?(path) = ATOMS.any? { path.to_s.include?(it) }
      end
    end
  end
end
