# frozen_string_literal: true

class SpeakersController < ApplicationController
  serves_section :speakers

  def index
    @speakers = Speaker.with_attached_avatar
  end

  def show
    @speaker = Speaker.with_session_details.friendly.find(params[:id])
    @rooms = Room.all
  end
end
