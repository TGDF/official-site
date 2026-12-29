# frozen_string_literal: true

class AdminNewsTool < NewsTool
  include AdminTool

  self.description = <<~TEXT.squish
    The news of a year, drafts included, newest first: list gives each article's title, slug, status
    and date, and names the fields that have no English; get gives one article in full. Take the slug
    that get needs from list.
  TEXT

  private

  # Deleted articles stay hidden, as the admin hides them.
  def articles = News.with_rich_text_translations.strict_loading
end
