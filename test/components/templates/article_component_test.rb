# frozen_string_literal: true

require "test_helper"

module Templates
  class ArticleComponentTest < ViewComponent::TestCase
    test "puts the related entries beside the article" do
      render_inline(ArticleComponent.new) do |page|
        page.with_related { "Latest" }
        "Article"
      end

      assert_selector "div.container > div", text: "Article"
      assert_selector "div.container > aside", text: "Latest"
    end

    test "leaves out the aside without related entries" do
      render_inline(ArticleComponent.new) { "Article" }

      assert_no_selector "aside"
    end
  end
end
