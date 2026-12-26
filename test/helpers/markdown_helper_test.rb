# frozen_string_literal: true

require "test_helper"

class MarkdownHelperTest < ActionView::TestCase
  test "writes rich text as Markdown" do
    news = news_with(%(<h2>Keynote</h2><p>Read <a href="https://tgdf.tw/coc">the <strong>code</strong></a></p><ul><li>One</li></ul>))

    assert_equal "## Keynote\n\nRead [the **code**](https://tgdf.tw/coc)\n\n- One", markdown(news.content)
  end

  test "keeps only the alt text of an image" do
    news = news_with(%(<figure><img src="https://files.tgdf.tw/a.png" alt="Stage photo"></figure><p>After<img src="b.png"></p>))

    assert_equal "Stage photo\n\nAfter", markdown(news.content)
  end

  test "drops what a page hides from screen readers" do
    assert_equal "## Rules\n\nBe kind", html_markdown(%(<h2>Rules</h2><hr aria-hidden="true"><p>Be kind</p>))
  end

  test "drops paragraphs that hold only spacing" do
    news = news_with("<p>Before</p><p>&nbsp;</p><p>After</p>")

    assert_equal "Before\n\nAfter", markdown(news.content)
  end

  test "writes spacing and headings without leftover markup" do
    news = news_with("<h2><strong>Event Info</strong></h2><p>Ended on May 25.&nbsp;Now</p>")

    assert_equal "## Event Info\n\nEnded on May 25. Now", markdown(news.content)
  end

  test "closes emphasis right before full-width punctuation" do
    news = news_with("<p><strong>票價</strong>。<strong>排隊</strong>：請配合</p>")

    assert_equal "**票價**。**排隊**：請配合", markdown(news.content)
  end

  test "writes nothing for missing rich text" do
    assert_equal "", markdown(nil)
  end

  private

  def news_with(html)
    News.new(content: html)
  end
end
