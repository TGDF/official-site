# frozen_string_literal: true

class AgendasController < ApplicationController
  def show
    @rooms = Room.all
    @days = Day.includes(times: { sessions: %i[room speakers tags] })
  end
end
