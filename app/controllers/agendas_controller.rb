# frozen_string_literal: true

class AgendasController < ApplicationController
  def show
    @rooms = Room.all
    @days = Day.with_schedule
  end
end
