# frozen_string_literal: true

require "test_helper"

class HeroComponentTest < ViewComponent::TestCase
  Crumb = Struct.new(:text, :url, :current?)

  test "titles the page under the trail to it, over a word assistive technology skips" do
    render_inline(HeroComponent.new(title: "議程表", word: "Agenda", breadcrumbs: [ Crumb.new("首頁", "/", false), Crumb.new("議程表", "/agenda", true) ]))

    assert_selector "h1", text: "議程表"
    assert_link "首頁", href: "/"
    assert_selector "[aria-hidden=true]", text: "AGENDA"
  end

  test "leaves the h1 to the page's own content without a title" do
    render_inline(HeroComponent.new)

    assert_no_selector "h1"
    assert_equal DesignSystem.registry.look(:hero, size: :sm).split.sort, page.find("div:first-child", match: :first)[:class].split.sort
  end
end
