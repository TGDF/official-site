# frozen_string_literal: true

class AgendasController < ApplicationController
  def show
    @rooms = Room.all
    @days = Day.includes(slots: [ :rooms, { session: %i[speakers tags] } ])
  end
end
