# frozen_string_literal: true

class AgendasController < ApplicationController
  serves_section :agenda

  def show
    @rooms = Room.all
    @days = current_site.announced?(:agenda) ? Day.with_schedule : Day.none
  end
end
