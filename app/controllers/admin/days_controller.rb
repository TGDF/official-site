# frozen_string_literal: true

module Admin
  class DaysController < Admin::BaseController
    before_action :find_day, except: %i[new create]
    before_action(only: %i[new edit]) { open_in_agenda_editor(@day&.id) }


    def new
      @day = Day.new
    end

    def edit; end

    def create
      @day = Day.new(day_params)
      return close_dialog_or_redirect_to(admin_agenda_path, notice: notice_for(@day)) if @day.save

      render :new, status: :unprocessable_content
    end

    def update
      return close_dialog_or_redirect_to(admin_agenda_path, notice: notice_for(@day)) if @day.update(day_params)

      render :edit, status: :unprocessable_content
    end

    def destroy
      @day.destroy
      close_dialog_or_redirect_to admin_agenda_path, notice: notice_for(@day)
    end

    private

    def find_day
      @day = Day.find(params[:id])
    end

    def day_params
      params.require(:day).permit(:label, :date)
    end
  end
end
