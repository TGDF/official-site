# frozen_string_literal: true

class NewsController < ApplicationController
  serves_section :news

  def index
    @news = News.published.latest.with_attached_thumbnail.with_rich_text_translations
  end

  def show
    @news = News.published.friendly.find(params[:id])
    @latest = News.recent_besides(@news)
  end
end
