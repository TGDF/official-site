# frozen_string_literal: true

class NightMarketController < ApplicationController
  serves_section :night_market

  def index
    @blocks = Block.ordered.localized.night_market.with_rich_text_content
    @sliders = Slider.localized.night_market.with_attached_image
    @games = NightMarket::Game.with_attached_thumbnail.with_rich_text_translations
  end
end
