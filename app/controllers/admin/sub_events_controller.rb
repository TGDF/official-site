# frozen_string_literal: true

module Admin
  class SubEventsController < Admin::BaseController
    before_action :find_sub_event, only: %i[edit update destroy]

    def index
      @sub_events = SubEvent.ordered
    end

    def new
      @sub_event = SubEvent.new
    end

    def edit; end

    def create
      Mobility.with_locale(I18n.default_locale) do
        @sub_event = SubEvent.new(sub_event_params)
        return redirect_to(admin_sub_events_path, notice: notice_for(@sub_event)) if @sub_event.save

        render :new, status: :unprocessable_content
      end
    end

    def update
      Mobility.with_locale(admin_current_resource_locale) do
        return redirect_to(admin_sub_events_path, notice: notice_for(@sub_event)) if @sub_event.update(sub_event_params)

        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @sub_event.destroy
      redirect_to admin_sub_events_path, notice: notice_for(@sub_event)
    end

    private

    def sub_event_params
      params.require(:sub_event).permit(:name, :location, :starts_on, :ends_on, :order)
    end

    def find_sub_event
      @sub_event = SubEvent.find(params[:id])
    end
  end
end
