# frozen_string_literal: true

# Agents read published news only; drafts stay with the editors.
class NewsQuery
  def all = News.published.latest

  def find(slug) = News.published.friendly.find(slug, allow_nil: true)
end
