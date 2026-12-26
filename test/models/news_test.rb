# frozen_string_literal: true

require "test_helper"

class NewsTest < ActiveSupport::TestCase
  test "belongs to an author" do
    author = admin_users(:admin)

    assert_equal author, News.new(author:).author

    news = News.new(author: nil)
    assert_not news.valid?
    assert_includes news.errors[:author], news.errors.generate_message(:author, :required)
  end

  test "requires a title" do
    news = News.new(title: nil)

    assert_not news.valid?
    assert news.errors.added?(:title, :blank)
  end

  test "requires a content" do
    news = News.new(content: nil)

    assert_not news.valid?
    assert news.errors.added?(:content, :blank)
  end

  test "refuses a duplicate slug within one site" do
    news = News.new(slug: news(:published).slug)

    assert_not news.valid?
    assert news.errors.of_kind?(:slug, :taken)
  end

  test "lists the recent published news besides the one being read" do
    read = news(:published)
    others = Array.new(5) do |i|
      News.create!(title: "News #{i}", content: "A news", slug: "news-#{i}", status: :published, author: admin_users(:admin),
                   created_at: read.created_at - (i + 1).days, thumbnail: fixture_file_upload("TGDF.png"))
    end

    assert_equal others.first(4), News.recent_besides(read).to_a
  end
end
