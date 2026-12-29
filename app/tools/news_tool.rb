# frozen_string_literal: true

class NewsTool < ApplicationTool
  self.title = "News"
  self.section = :news
  self.description = <<~TEXT.squish
    The published news of a year, newest first: list gives each article's title, date and link;
    get gives one article in full. Take the slug that get needs from the last part of an article's
    link in list.
  TEXT
  self.actions = %w[list get]
  argument :slug, "string", "The article's slug, the last part of its link in list; get needs it."

  def list(**) = render(template: "news/index", assigns: { news: with_tenant { articles.latest.to_a } })

  def get(slug: nil)
    return error("get needs slug. Call news with action list for the article links.") unless slug

    news = with_tenant { articles.friendly.find(slug, allow_nil: true) }
    return error("No article #{slug} in #{@site.domain}. Call news with action list for the article links.") unless news

    render(template: "news/show", assigns: { news: })
  end

  private

  def articles = News.published
end
