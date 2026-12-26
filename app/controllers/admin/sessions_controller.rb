# frozen_string_literal: true

module Admin
  class SessionsController < Admin::BaseController
    before_action :find_session, except: %i[index new create]

    def index
      @sessions = Session.with_schedule
      @days = @sessions.sort_by(&:schedule_order).group_by { it.slot&.day }
      @room_count = Room.count
    end

    def new
      @session = Session.new
    end

    def edit; end

    def create
      Mobility.with_locale(I18n.default_locale) do
        @session = Session.new(session_params)
        return redirect_to(admin_sessions_path, notice: notice_for(@session)) if @session.save

        render :new, status: :unprocessable_content
      end
    end

    def update
      Mobility.with_locale(admin_current_resource_locale) do
        return redirect_to(admin_sessions_path, notice: notice_for(@session)) if @session.update(session_params)

        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @session.destroy
      redirect_to admin_sessions_path, notice: notice_for(@session)
    end

    private

    def find_session
      @session = Session.find(params[:id])
    end

    def session_params
      params
        .require(:session)
        .permit(:subject, :description, :language, :translated_language, :translated_type,
                speaker_ids: [], tag_ids: [])
    end
  end
end
