# frozen_string_literal: true

require "test_helper"

class NewsTest < ActiveSupport::TestCase
  test "belongs to an author" do
    author = create(:admin_user)

    assert_equal author, build(:news, author:).author

    news = build(:news, author: nil)
    assert_not news.valid?
    assert_includes news.errors[:author], news.errors.generate_message(:author, :required)
  end

  test "requires a title" do
    news = build(:news, title: nil)

    assert_not news.valid?
    assert news.errors.added?(:title, :blank)
  end

  test "requires a content" do
    news = build(:news, content: nil)

    assert_not news.valid?
    assert news.errors.added?(:content, :blank)
  end

  test "refuses a duplicate slug within one site" do
    create(:news, slug: "taken-slug")

    assert_not build(:news, slug: "taken-slug").valid?
  end
end
