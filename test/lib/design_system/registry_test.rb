# frozen_string_literal: true

require "test_helper"

class DesignSystem::RegistryTest < ActiveSupport::TestCase
  THEME = <<~CSS
    @theme inline {
      --color-primary: var(--theme-primary);
      --color-border: var(--theme-border);
      --spacing-4: 1rem;
      --radius-md: 0.375rem;
      --text-body: var(--text-base);
      --text-body--line-height: 1.5;
      --font-weight-semibold: 600;
      --border-width-thin: 1px;
    }
    @utility duration-base {
    }
  CSS
  CLASSES = { "layout" => [ "flex|hidden|items-center", "(?:w|h)-\\(--[a-z-]+\\)" ], "keywords" => [ "truncate" ], "vendor" => [ "fa-[a-z]+" ] }.freeze

  # Looks are written as string-keyed arguments, which Ruby gathers with the keywords.
  def registry(looks = {}, fragments: {}, strict: true, **written)
    looks = looks.merge(written)
    DesignSystem::Registry.new({ "classes" => CLASSES, "fragments" => fragments, "looks" => looks }, DesignSystem::Tokens.parse(THEME), strict:)
  end

  test "builds a look from its base, the chosen values and the defaults" do
    looks = registry("button" => { "base" => "flex", "variants" => { "size" => { "sm" => "p-4", "md" => "text-body" },
                                                                     "tone" => { "plain" => nil, "brand" => "text-primary" } },
                                   "defaults" => { "size" => "md" } })

    assert_equal "flex text-body", looks.look(:button)
    assert_equal "flex p-4 text-primary", looks.look(:button, size: :sm, tone: :brand)
  end

  test "refuses a name, slot, axis or value nobody declared" do
    looks = registry("text" => { "variants" => { "tone" => { "plain" => nil } }, "required" => [] })

    assert_raises(DesignSystem::Registry::Error) { looks.look(:heading) }
    assert_raises(DesignSystem::Look::Error) { looks.look(:text, :label) }
    assert_raises(DesignSystem::Look::Error) { looks.look(:text, size: :sm) }
    assert_raises(DesignSystem::Look::Error) { looks.look(:text, tone: :loud) }
  end

  test "requires the axes a look names as required" do
    looks = registry("heading" => { "variants" => { "role" => { "body" => "text-body" } }, "required" => [ "role" ] })

    assert_raises(DesignSystem::Look::Error) { looks.look(:heading) }
    assert_equal "text-body", looks.look(:heading, role: :body)
  end

  test "adds a value to each slot it names, and builds a slot from another look" do
    looks = registry("text" => { "variants" => { "tone" => { "brand" => "text-primary" } } },
                     "alert" => { "base" => "flex", "slots" => { "message" => [ { "ref" => "text", "tone" => "brand" }, "truncate" ] },
                                  "variants" => { "kind" => { "info" => { "root" => "border-border", "message" => "font-semibold" } } } })

    assert_equal "flex border-border", looks.look(:alert, kind: :info)
    assert_equal "text-primary truncate font-semibold", looks.look(:alert, :message, kind: :info)
  end

  test "applies a compound rule when every axis it names matches" do
    looks = registry("card" => { "variants" => { "tone" => { "plain" => nil, "brand" => nil }, "size" => { "sm" => nil } },
                                 "compound" => [ { "when" => { "tone" => "brand", "size" => "sm" }, "class" => "@ring p-4" } ] },
                     fragments: { "ring" => "focus-visible:border-primary" })

    assert_equal "focus-visible:border-primary p-4", looks.look(:card, tone: :brand, size: :sm)
    assert_empty looks.look(:card, tone: :plain, size: :sm)
  end

  test "fails to load a look written with a raw value" do
    error = assert_raises(DesignSystem::Registry::Error) { registry("box" => { "base" => "flex p-5 rounded-[3px]" }) }

    assert_includes error.message, "box.base: `p-5`"
    assert_includes error.message, "box.base: `rounded-[3px]`"
  end

  test "lets a caller add layout only" do
    looks = registry("box" => { "base" => "flex" })

    assert_equal "flex hidden lg:items-center w-(--size)", looks.look(:box, extra: "hidden lg:items-center w-(--size)")
    assert_raises(DesignSystem::Registry::Error) { looks.look(:box, extra: "hidden text-primary") }
    assert_equal "flex text-primary", registry({ "box" => { "base" => "flex" } }, strict: false).look(:box, extra: "text-primary")
  end

  test "passes classes another look built, and lists an axis's values" do
    looks = registry("box" => { "base" => "flex", "variants" => { "gap" => { "4" => "gap-4" } } })

    assert_equal "flex flex gap-4", looks.look(:box, extra: looks.look(:box, gap: 4))
    assert_equal %i[4], looks.values(:box, :gap)
  end

  test "refuses a token that rewrites a layout class" do
    tokens = DesignSystem::Tokens.parse("@theme inline {\n  --spacing-block: 2rem;\n}")
    classes = CLASSES.merge("layout" => [ "inline-block" ])

    error = assert_raises(DesignSystem::Registry::Error) do
      DesignSystem::Registry.new({ "classes" => classes, "fragments" => {}, "looks" => { "link" => { "base" => "inline-block" } } }, tokens, strict: true)
    end
    assert_includes error.message, "`inline-block`"
  end

  # A size or a padding is one scale, so a value that also sets something else belongs to another axis.
  test "every step of a scale sets the same properties" do
    looks = JSON.parse(Rails.root.join(DesignSystem::Registry::CONFIG).read).fetch("looks")

    looks.each do |name, spec|
      spec.fetch("variants", {}).slice("size", "padding").each do |axis, values|
        steps = values.compact.transform_values { |classes| (classes.is_a?(Hash) ? classes.values.join(" ") : classes).split.map { it[/\A[a-z]+/] }.sort }

        assert_operator steps.values.uniq.size, :<=, 1, "#{name}.#{axis}: #{steps}"
      end
    end
  end

  # The page's edges are one decision, so whatever stands in them at every width refers to the look that holds it.
  test "only the container look places content between the page's edges" do
    registry = DesignSystem::Registry.load(Rails.root)
    looks = JSON.parse(Rails.root.join(DesignSystem::Registry::CONFIG).read).fetch("looks")
    writers = looks.select do |name, spec|
      DesignSystem::Look.new(name, spec, registry).enum_for(:each_string).any? { |_, part| part.split.include?("px-gutter") }
    end

    assert_equal %w[container], writers.keys
    assert_raises(DesignSystem::Registry::Error) { registry.layout("px-gutter") }
  end

  test "loads the project's registry" do
    assert_includes DesignSystem::Registry.load(Rails.root).names, "button"
  end
end
