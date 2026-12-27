# frozen_string_literal: true

class PagesController < ApplicationController
  def index
    @news = News.recent
    @sliders = Slider.localized.home.with_attached_image
    @sub_events = SubEvent.ordered
    @plans = Plan.ordered.with_rich_text_translations
    @sponsors = Sponsor.by_level.with_attached_logo.to_a
  end

  def coc; end
end
