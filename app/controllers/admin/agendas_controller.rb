# frozen_string_literal: true

module Admin
  # The agenda editor: one day at a time, with its rooms, its slots and the sessions no slot holds
  # yet, where days, rooms and slots are added and changed in dialogs over the schedule.
  class AgendasController < Admin::BaseController
    def show
      @days = Day.order(:date, :id)
      @day = @days.find { |day| day.id.to_s == params[:day] } || @days.first
      @rooms = Room.all
      @slots = @day ? @day.slots.in_schedule : Slot.none
      @unscheduled = Session.where(slot_id: nil)
    end
  end
end
