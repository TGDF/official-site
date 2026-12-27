# frozen_string_literal: true

module Agenda
  # What a visitor does with the whole agenda, from buttons that stay in the corner of the screen: jump to
  # what runs now, and narrow every day to the rooms, languages and tags they pick. Options of one kind
  # widen each other, and the kinds narrow each other. A kind with a single option has nothing to pick, and
  # without any kind only the jump is left.
  #
  # It only offers the options and the buttons; `agenda-filter` and `agenda-now` on an ancestor do the work.
  class PanelComponent < ViewComponent::Base
    include LooksHelper

    def initialize(days:, rooms:)
      super()
      @days = days
      @rooms = rooms
    end

    # Each kind's options as value, name and how many sessions it holds; a room is known by its name alone.
    def kinds
      @kinds ||= {
        room: @rooms.map { |room| [ room.id, room.name ] },
        language: tally(&:spoken_languages).map { |language, count| [ language, t(".languages.#{language.downcase}"), count ] },
        tag: tally(&:tags).map { |tag, count| [ tag.id, tag.name, count ] }
      }.select { |_kind, options| options.many? }
    end

    private

    # The most common first.
    def tally(&) = sessions.flat_map(&).tally.sort_by.with_index { |(_option, count), index| [ -count, index ] }

    def sessions = @sessions ||= @days.flat_map(&:slots).filter_map(&:session)
  end
end
