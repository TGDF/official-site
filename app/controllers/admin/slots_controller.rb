# frozen_string_literal: true

module Admin
  class SlotsController < Admin::BaseController
    before_action :find_slot, except: %i[new create]
    before_action(only: %i[new edit]) { open_in_agenda_editor(@slot&.day_id || params.dig(:slot, :day_id)) }


    # The agenda editor fills in the day, time and rooms a drag selected, and the session dragged in.
    def new
      @slot = Slot.new(params.fetch(:slot, {}).permit(:day_id, :starts_at, :ends_at, :session_id, room_ids: []))
    end

    def edit; end

    def create
      Mobility.with_locale(I18n.default_locale) do
        @slot = Slot.new(slot_params)
        return close_dialog_or_redirect_to(admin_agenda_path, notice: notice_for(@slot)) if @slot.save

        render :new, status: :unprocessable_content
      end
    end

    def update
      Mobility.with_locale(admin_current_resource_locale) do
        return close_dialog_or_redirect_to(admin_agenda_path, notice: (notice_for(@slot) unless params[:dragged])) if @slot.update(slot_params)

        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @slot.destroy
      close_dialog_or_redirect_to admin_agenda_path, notice: notice_for(@slot)
    end

    private

    def find_slot
      @slot = Slot.find(params[:id])
    end

    # Unchecking every room sends no room_ids, which still means no rooms.
    def slot_params
      params.require(:slot).permit(:day_id, :starts_at, :ends_at, :title, :session_id, room_ids: []).reverse_merge(room_ids: [])
    end
  end
end
