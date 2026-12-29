# frozen_string_literal: true

require "test_helper"

class ColorSchemeComponentTest < ViewComponent::TestCase
  test "names every scheme it turns to" do
    render_inline(ColorSchemeComponent.new)

    assert_selector "button[type=button][data-action='color-scheme#next'] .sr-only", count: 3
    assert_equal %w[外觀：自動 外觀：淺色 外觀：深色], page.all(".sr-only").map(&:text)
  end

  test "writes the names out where it is labelled" do
    I18n.with_locale(:en) { render_inline(ColorSchemeComponent.new(labelled: true)) }

    assert_no_selector ".sr-only"
    assert_button "Appearance: Auto"
  end
end
