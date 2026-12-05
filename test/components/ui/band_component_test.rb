# frozen_string_literal: true

require "test_helper"

module Ui
  class BandComponentTest < ViewComponent::TestCase
    test "fills a strip in the brand colour as an inverse tone scope" do
      render_inline(BandComponent.new(tag: :h1, padding: :heading)) { "Gold" }

      assert_selector "h1[data-tone=inverse]", text: "Gold"
      assert_equal look(:band, padding: :heading), classes(page.find("h1"))
    end

    test "keeps the caller's data and layout" do
      render_inline(BandComponent.new(tag: :section, id: "sessions", padding: :part, class: "w-full", data: { controller: "x" })) { "Talks" }

      assert_selector "section#sessions.w-full[data-tone=inverse][data-controller=x]", text: "Talks"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
