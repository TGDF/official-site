# frozen_string_literal: true

require "test_helper"

module Ui
  class StripComponentTest < ViewComponent::TestCase
    test "fills a strip in the brand colour as an inverse tone scope" do
      render_inline(StripComponent.new(tag: :h1, size: :sm)) { "Gold" }

      assert_selector "h1[data-tone=inverse]", text: "Gold"
      assert_equal look(:strip, size: :sm), classes(page.find("h1"))
    end

    test "keeps the page's own colours on a muted strip" do
      render_inline(StripComponent.new(tone: :muted, size: :md, tag: :nav)) { "Trail" }

      assert_selector "nav.bg-muted.text-foreground:not([data-tone])", text: "Trail"
    end

    test "takes the corner off the bar naming a picture" do
      render_inline(StripComponent.new(size: :sm, cut: :sm)) { "Aotoki" }

      assert_selector "div.cut-br-sm:not(.bg-background)[data-tone=inverse]", text: "Aotoki"
    end

    test "keeps the caller's data and layout" do
      render_inline(StripComponent.new(tag: :section, id: "sessions", size: :md, class: "w-full", data: { controller: "x" })) { "Talks" }

      assert_selector "section#sessions.w-full[data-tone=inverse][data-controller=x]", text: "Talks"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
