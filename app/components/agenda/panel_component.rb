# frozen_string_literal: true

module Agenda
  # What a visitor does with the whole agenda, from buttons that stay in the corner of the screen: jump to
  # what runs now, keep favourites, and narrow every day. The panel they open has two pages under its tabs.
  #
  # - Picks: the rooms, languages and tags to show. Options of one kind widen each other, and the kinds
  #   narrow each other. A kind with a single option has nothing to pick and is left out.
  # - Favourites: the starred sessions by day and time, a switch that leaves only them in the agenda, and a
  #   link that carries them to another device, which asks before it adds them. The link is a QR code too,
  #   for a phone's own camera: an app that scans it would keep them in a browser of its own.
  #
  # It only offers the parts; `agenda-filter`, `agenda-favorites`, `agenda-panel` and `agenda-now` on an
  # ancestor do the work.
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

    def sessions? = sessions.any?

    # The days with their sessions' slots in order, for the list of favourites.
    def schedule
      @days.filter_map do |day|
        slots = day.slots.select(&:session).sort_by { |slot| [ slot.starts_at, rooms_of(slot).first&.order.to_i ] }
        [ day, slots ] if slots.any?
      end
    end

    # The rooms of a slot, none for the whole venue's.
    def room_names(slot)
      rooms = rooms_of(slot)
      rooms.map(&:name).join(", ") if rooms.size < @rooms.size || @rooms.one?
    end

    # A page of the panel, its foot included; the first is the one it opens at.
    def page(name, **) = { hidden: (true unless name == first_page), data: { agenda_panel_target: "page", page: name }, ** }

    def first_page = kinds.any? ? :picks : :favorites

    # A text whose number the scripts fill in, in its singular and plural forms.
    def counted(key) = { one: t(".#{key}_one"), other: t(".#{key}_other") }

    private

    def rooms_of(slot) = @rooms.select { |room| slot.room_ids.include?(room.id) }

    # The most common first.
    def tally(&) = sessions.flat_map(&).tally.sort_by.with_index { |(_option, count), index| [ -count, index ] }

    def sessions = @sessions ||= @days.flat_map(&:slots).filter_map(&:session)
  end
end
