# frozen_string_literal: true

class PagesController < ApplicationController
  def index
    @news = News.published.latest
                .with_attached_thumbnail
                .limit(Settings.news.latest.size)
    @sliders = Slider.localized.home.with_attached_image
    @plans = Plan.ordered
    @sponsors = Sponsor.with_attached_logo.to_a
  end

  def coc; end
end
