# frozen_string_literal: true

require "test_helper"

module Ui
  class ProseComponentTest < ViewComponent::TestCase
    test "spans the full width by default in the theme's colours" do
      render_inline(ProseComponent.new) { "<p>Hi</p>".html_safe }

      assert_equal look(:prose), page.find("div.prose")[:class]
      assert_selector "div.prose.prose-theme.max-w-none p", text: "Hi"
    end

    test "keeps a readable width in its tag" do
      render_inline(ProseComponent.new(width: :readable, tag: :article, class: "grow"))

      assert_selector "article.prose.grow:not(.max-w-none)"
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
