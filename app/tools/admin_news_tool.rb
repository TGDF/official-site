# frozen_string_literal: true

class AdminNewsTool < NewsTool
  include AdminTool

  private

  # Deleted articles stay hidden, as the admin hides them.
  def articles = News.with_rich_text_translations.strict_loading
end
