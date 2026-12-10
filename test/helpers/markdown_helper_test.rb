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

  test "drops paragraphs that hold only spacing" do
    news = news_with("<p>Before</p><p>&nbsp;</p><p>After</p>")

    assert_equal "Before\n\nAfter", markdown(news.content)
  end

  test "writes nothing for missing rich text" do
    assert_equal "", markdown(nil)
  end

  private

  def news_with(html)
    News.new(content: html)
  end
end
