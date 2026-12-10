# frozen_string_literal: true

# Agents read published news only; drafts stay with the editors.
class NewsQuery
  def all = News.published.latest

  def find(slug) = News.published.find_by(slug:)
end
