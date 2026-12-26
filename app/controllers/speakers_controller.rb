# frozen_string_literal: true

class SpeakersController < ApplicationController
  serves_section :speakers

  # Speakers still to be announced leave the list empty, as before there are any, and have no page.
  before_action(only: :show) { not_found unless current_site.announced?(:speakers) }

  def index
    @speakers = current_site.announced?(:speakers) ? Speaker.with_attached_avatar : Speaker.none
  end

  def show
    @speaker = Speaker.with_session_details.friendly.find(params[:id])
    @rooms = Room.all
  end
end
