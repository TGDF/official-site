# frozen_string_literal: true

class NewsController < ApplicationController
  serves_section :news

  def index
    @news = News.published.latest.with_attached_thumbnail.with_rich_text_translations
  end

  def show
    @latest = News.recent
    @news = News.published.friendly.find(params[:id])
  end
end
