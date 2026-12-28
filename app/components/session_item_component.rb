# frozen_string_literal: true

# One of a speaker's sessions on their page: its day (or TBA before it has a slot) on a ribbon, its title,
# its date, time and rooms, its language when that is not the page's or is interpreted, its tags and its
# description. `rooms:` are the venue's, so a session over all of them says so instead of listing them. While
# the agenda is to be announced, `tba:` keeps its day, time and rooms back.
class SessionItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :session

  def initialize(session:, rooms: [], tba: false)
    super()
    @session = session
    @rooms = rooms
    @tba = tba
  end

  private

  def slot = (@session.slot unless @tba)

  # What to know before going, each under the icon that names its kind.
  def facts
    { "calendar" => slot && l(slot.day.date, format: :weekday), "clock" => slot&.period, "map-pin" => slot && place,
      "languages" => (languages if @session.foreign_to?(I18n.locale)) }.compact_blank
  end

  def place
    return t(".whole_venue") if slot.rooms.many? && slot.rooms.size == @rooms.size

    slot.rooms.map(&:name).join(", ")
  end

  def languages
    return t(".lang.#{@session.language.downcase}") unless @session.translated?

    [ @session.languages, translation ].join(" ")
  end

  def translation
    to = t(".lang.#{@session.translated_language.downcase}")
    @session.translated_type.present? ? t(".#{@session.translated_type}", to:) : "to #{to}"
  end
end
