# frozen_string_literal: true

class AgendasController < ApplicationController
  def show
    @rooms = Room.all
    @days = if slot_schedule?
              Day.includes(slots: [ :rooms, { session: %i[speakers tags] } ])
    else
              Day.includes(times: { sessions: %i[room speakers tags] })
    end
  end
end
