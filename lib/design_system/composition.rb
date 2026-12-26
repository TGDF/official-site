# frozen_string_literal: true

module DesignSystem
  # Which component renders which, read from their sources, so the levels of docs/design-system.md can be
  # checked: each part is built from the level below it, once, up to a page. A component's level is the one
  # its preview is filed under; a part without a preview is an entry of another, such as a table's row, and
  # counts as an atom.
  class Composition
    LEVELS = %w[atoms molecules recipes organisms templates].freeze
    REFERENCE = /((?:[A-Z]\w*::)*[A-Z]\w*Component)\b/
    # The options that pick a part's look. What an option is set to in Ruby cannot be read, so it counts as open.
    LOOKS = /\b(tone|cut|width|stretched|underline|padding|weight|orientation|variant|size): (:\w+|true|false)/
    # The atoms other parts are laid on: two parts starting on the same ground are one part written twice.
    GROUNDS = %w[Ui::Surface Ui::Strip Ui::Image].freeze

    attr_reader :levels, :parts

    def initialize(root)
      @root = Pathname(root)
      files = @root.glob("app/components/**/*_component.rb")
      @sources = files.to_h { |file| [ name(file), read(file) + read(file.sub_ext(".html.erb")) ] }
      @levels = @sources.keys.index_with { |component| level(component) }
      @parts = @sources.to_h { |component, source| [ component, references(source, component) - [ component ] ] }
    end

    # The components no page, layout or helper reaches, through whatever renders them.
    def unreachable
      queue = pages.flat_map { references(it) } + form_controls
      reached = Set.new
      while (component = queue.pop)
        queue.concat(@parts.fetch(component)) if reached.add?(component)
      end
      @sources.keys - reached.to_a
    end

    # The components rendering a part of a level above their own.
    def inverted = @parts.to_h { |component, parts| [ component, parts.select { rank(it) > rank(component) } ] }.compact_blank

    # The atoms each template takes past the organisms: it owns where things stand, not what they are made of.
    def skipping(allowed:)
      @parts.select { |component, _| @levels[component] == "templates" }
            .transform_values { |parts| parts.select { @levels[it] == "atoms" } - allowed }.compact_blank
    end

    # The parts laid on the same ground with the same looks in more than one component above the atoms.
    def repeated
      runs = Hash.new { |hash, key| hash[key] = Set.new }
      @sources.each do |component, source|
        next if @levels[component] == "atoms"

        drawn(source, component).each_cons(2) { |ground, part| runs[[ ground, part ]] << component if GROUNDS.include?(ground.first) }
      end
      runs.transform_values(&:to_a).select { |_, components| components.many? }
    end

    private

    def name(file) = file.relative_path_from(@root.join("app/components")).to_s.delete_suffix("_component.rb").camelize

    def rank(component) = LEVELS.index(@levels[component])

    def level(component)
      preview = @root.join("test/components/previews/#{component.underscore}_component_preview.rb")
      preview.exist? ? preview.read[/@logical_path (\w+)/, 1] : LEVELS.first
    end

    # A source without its comments, which name components they do not render.
    def read(file) = file.exist? ? file.read.gsub(/<%#.*?%>/m, "").gsub(/^\s*#.*$/, "") : ""

    def references(source, from = nil) = source.scan(REFERENCE).flatten.filter_map { resolve(it, from) }.uniq

    def resolve(reference, from)
      short = reference.delete_suffix("Component")
      [ ("#{from.deconstantize}::#{short}" if from), short ].compact.find { @sources.key?(it) }
    end

    # Each part a source draws, in order, with the looks it picks.
    def drawn(source, component)
      source.scan(/#{REFERENCE}(?=\.new\(?([^\n]*))/).filter_map do |reference, line|
        part = resolve(reference, component)
        arguments = line.split(REFERENCE).first.to_s # a part inside this one, on the same line, picks its own
        # An image's variant is the size of its file.
        looks = arguments.scan(LOOKS).reject { |option, _| option == "variant" && part == "Ui::Image" }
        [ part, looks.map { _1.join(" ") }.sort ] if part
      end
    end

    def pages = @root.glob("app/{views,helpers,controllers}/**/*.{erb,rb}").map { read(it) }

    # A form's builder draws the controls, so every view with a form reaches them.
    def form_controls = references(read(@root.join("app/form_builders/ui/form_builder.rb")), "Ui::Form")
  end
end
