# frozen_string_literal: true

require "test_helper"

module Ui
  class FigureComponentTest < ViewComponent::TestCase
    test "names its picture with a link over the whole figure" do
      render_figure(href: "/speakers/1", link: { target: "_blank" }, tag: :article)

      assert_selector "article.relative > div > span img.w-full"
      assert_selector "article h3 a[data-stretched][target=_blank][href='/speakers/1']", text: "九日"
      assert_selector "article", text: "Caption"
    end

    test "names its picture in plain text without an address" do
      render_figure(href: "")

      assert_selector "h3", text: "九日"
      assert_no_selector "a"
    end

    private

    def render_figure(**)
      speaker = Speaker.new(avatar: fixture_file_upload("Aotoki.jpg")).tap { it.save!(validate: false) }
      render_inline(FigureComponent.new(name: "九日", level: 3, **)) do |figure|
        figure.with_image(record: speaker, field: :avatar, variant: :v1)
        "Caption"
      end
    end
  end
end
