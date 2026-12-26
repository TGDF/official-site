# frozen_string_literal: true

require "test_helper"

module Templates
  class ArticleComponentTest < ViewComponent::TestCase
    test "puts the related entries under their title after the article" do
      render_inline(ArticleComponent.new) do |page|
        page.with_related(title: "最新消息") { "Latest" }
        "Article"
      end

      assert_text(/Article.*Latest/m)
      assert_selector "aside h2", text: "最新消息"
    end

    test "leaves out the aside without related entries" do
      render_inline(ArticleComponent.new) { "Article" }

      assert_no_selector "aside"
    end
  end
end
