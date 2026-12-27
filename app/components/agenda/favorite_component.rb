# frozen_string_literal: true

module Agenda
  # One session in the list of a visitor's favourites: when and where it is, its title, which leads to it in
  # the agenda, and the star that takes it off. The server lists every session hidden, and `agenda-favorites`
  # shows the kept ones; one taken off stays, `data-removed`, until the list is opened again, so a slip is
  # mended where it happened. It says when its time overlaps another favourite's.
  class FavoriteComponent < ViewComponent::Base
    include LooksHelper

    def initialize(slot:, rooms: nil, **html)
      super()
      @slot = slot
      @session = slot.session
      @rooms = rooms
      @html = html
    end

    def data
      { agenda_favorites_target: "row", session: @session.id, starts_at: clock(@slot.starts_at), ends_at: clock(@slot.ends_at) }
    end

    private

    def clock(time) = time.strftime("%H:%M")
  end
end
