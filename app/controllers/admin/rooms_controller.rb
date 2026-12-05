# frozen_string_literal: true

module Admin
  class RoomsController < Admin::BaseController
    before_action :find_room, except: %i[index new create]

    def index
      @rooms = Room.all
    end

    # A new room goes after the last one, the column the agenda editor adds it as.
    def new
      @room = Room.new(order: Room.maximum(:order).to_i + 1)
    end

    def edit; end

    def create
      @room = Room.new(room_params)
      return close_dialog_or_redirect_to(admin_rooms_path) if @room.save

      render :new, status: :unprocessable_content
    end

    def update
      return close_dialog_or_redirect_to(admin_rooms_path) if @room.update(room_params)

      render :edit, status: :unprocessable_content
    end

    # A room a slot occupies stays; the dialog shows why, the list page says it in an alert.
    def destroy
      return render(:edit, status: :unprocessable_content) if !@room.destroy && turbo_frame_request?

      close_dialog_or_redirect_to admin_rooms_path, alert: @room.errors.full_messages.to_sentence.presence
    end

    private

    def find_room
      @room = Room.find(params[:id])
    end

    def room_params
      params.require(:room).permit(:name, :order)
    end
  end
end
