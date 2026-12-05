# frozen_string_literal: true

module Admin
  module Rooms
    # Moves a room to another column of the schedule, as the agenda editor's drag of its name asks.
    # A refused move opens the room's form with the reason.
    class PositionsController < Admin::BaseController
      def update
        @room = Room.find(params[:room_id])
        return close_dialog_or_redirect_to(admin_agenda_path) if @room.move_to(params.require(:position).to_i)

        render "admin/rooms/edit", status: :unprocessable_content
      end
    end
  end
end
