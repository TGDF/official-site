# frozen_string_literal: true

require "test_helper"

module Ui
  class ProseComponentTest < ViewComponent::TestCase
    test "spans the full width by default" do
      render_inline(ProseComponent.new) { "<p>Hi</p>".html_safe }

      assert_selector "div.prose.break-words.max-w-none p", text: "Hi"
    end

    test "keeps a readable width in the inverse tone" do
      render_inline(ProseComponent.new(width: :readable, tone: :inverse, tag: :article))

      assert_selector "article.prose.prose-inverse:not(.max-w-none)"
    end
  end
end
