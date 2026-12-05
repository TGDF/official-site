# frozen_string_literal: true

class PagesController < ApplicationController
  def index
    @news = News.recent
    @sliders = Slider.localized.home.with_attached_image
    @plans = Plan.ordered.with_rich_text_translations
    @sponsors = Sponsor.with_attached_logo.to_a
  end

  def coc; end
end
