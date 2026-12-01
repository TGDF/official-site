# frozen_string_literal: true

class NewsController < ApplicationController
  def index
    @news = News.published.latest.with_attached_thumbnail
  end

  def show
    @latest = News.published.latest
                  .with_attached_thumbnail
                  .limit(Settings.news.latest.size)
    @news = News.friendly.find(params[:id])
  end
end
