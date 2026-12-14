# frozen_string_literal: true

class IndieSpacesController < ApplicationController
  serves_section :indie_spaces

  def index
    @sliders = Slider.localized.indie_spaces.with_attached_image
    @games = IndieSpace::Game.with_attached_thumbnail.with_rich_text_translations
  end
end
