# frozen_string_literal: true

require "test_helper"

class DesignSystem::RegistryTest < ActiveSupport::TestCase
  THEME = <<~CSS
    @theme inline {
      --color-primary: var(--theme-primary);
      --color-border: var(--theme-border);
      --spacing-part: 1rem;
      --radius-control: 0.375rem;
      --text-body: var(--text-base);
      --text-body--line-height: 1.5;
      --font-weight-strong: 600;
      --border-width-hairline: 1px;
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
    looks = registry("button" => { "base" => "flex", "variants" => { "size" => { "sm" => "p-part", "md" => "text-body" },
                                                                     "tone" => { "plain" => nil, "brand" => "text-primary" } },
                                   "defaults" => { "size" => "md" } })

    assert_equal "flex text-body", looks.look(:button)
    assert_equal "flex p-part text-primary", looks.look(:button, size: :sm, tone: :brand)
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

  test "keys a default by another axis" do
    looks = registry("card" => { "variants" => { "variant" => { "raised" => nil, "flat" => nil },
                                                 "shape" => { "round" => "rounded-control", "square" => "border-border" } },
                                 "defaults" => { "variant" => "raised", "shape" => { "by" => "variant", "round" => [ "raised" ], "else" => "square" } } })

    assert_equal "rounded-control", looks.look(:card)
    assert_equal "border-border", looks.look(:card, variant: :flat)
    assert_equal "rounded-control", looks.look(:card, variant: :flat, shape: :round)
  end

  test "adds a value to each slot it names, and builds a slot from another look" do
    looks = registry("text" => { "variants" => { "tone" => { "brand" => "text-primary" } } },
                     "alert" => { "base" => "flex", "slots" => { "message" => [ { "ref" => "text", "tone" => "brand" }, "truncate" ] },
                                  "variants" => { "kind" => { "info" => { "root" => "border-border", "message" => "font-strong" } } } })

    assert_equal "flex border-border", looks.look(:alert, kind: :info)
    assert_equal "text-primary truncate font-strong", looks.look(:alert, :message, kind: :info)
  end

  test "takes a list for a multiple axis and applies compound rules" do
    looks = registry("card" => { "variants" => { "with" => { "hover" => "hover:border-primary", "focus" => "@ring" }, "size" => { "sm" => nil } },
                                 "multiple" => [ "with" ], "compound" => [ { "when" => { "with" => "focus", "size" => "sm" }, "class" => "p-part" } ] },
                     fragments: { "ring" => "focus-visible:border-primary" })

    assert_equal "hover:border-primary focus-visible:border-primary p-part", looks.look(:card, with: %i[hover focus], size: :sm)
    assert_raises(DesignSystem::Look::Error) { looks.look(:card, size: %i[sm sm]) }
  end

  test "fails to load a look written with a raw value" do
    error = assert_raises(DesignSystem::Registry::Error) { registry("box" => { "base" => "flex p-4 rounded-[3px]" }) }

    assert_includes error.message, "box.base: `p-4`"
    assert_includes error.message, "box.base: `rounded-[3px]`"
  end

  test "lets a caller add layout only" do
    looks = registry("box" => { "base" => "flex" })

    assert_equal "flex hidden lg:items-center w-(--size)", looks.look(:box, extra: "hidden lg:items-center w-(--size)")
    assert_raises(DesignSystem::Registry::Error) { looks.look(:box, extra: "hidden text-primary") }
    assert_equal "flex text-primary", registry({ "box" => { "base" => "flex" } }, strict: false).look(:box, extra: "text-primary")
  end

  test "passes classes another look built, and lists an axis's values" do
    looks = registry("box" => { "base" => "flex", "variants" => { "gap" => { "part" => "gap-part" } } })

    assert_equal "flex flex gap-part", looks.look(:box, extra: looks.look(:box, gap: :part))
    assert_equal %i[part], looks.values(:box, :gap)
  end

  test "refuses a token that rewrites a layout class" do
    tokens = DesignSystem::Tokens.parse("@theme inline {\n  --spacing-block: 2rem;\n}")
    classes = CLASSES.merge("layout" => [ "inline-block" ])

    error = assert_raises(DesignSystem::Registry::Error) do
      DesignSystem::Registry.new({ "classes" => classes, "fragments" => {}, "looks" => { "link" => { "base" => "inline-block" } } }, tokens, strict: true)
    end
    assert_includes error.message, "`inline-block`"
  end

  test "loads the project's registry" do
    assert_includes DesignSystem::Registry.load(Rails.root).names, "button"
  end
end
