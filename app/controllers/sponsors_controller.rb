# frozen_string_literal: true

class SponsorsController < ApplicationController
  serves_section :sponsors

  def index
    @sponsor_levels = SponsorLevel.includes(sponsors: [ { logo_attachment: :blob }, :rich_text_translations ])
  end
end
