# frozen_string_literal: true

# One of a speaker's sessions on their page: its day (or TBA before it has a slot) on a ribbon, its title,
# its date, time and rooms, how it is interpreted when it is, its tags and its description. `rooms:` are the
# venue's, so a session over all of them says so instead of listing them.
class SessionItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :session

  def initialize(session:, rooms: [])
    super()
    @session = session
    @rooms = rooms
  end

  private

  def slot = @session.slot

  # What to know before going, each under the icon that names its kind.
  def facts
    { "calendar" => slot && l(slot.day.date, format: t(".date")), "clock" => slot&.period, "map-pin" => slot && place,
      "languages" => ([ @session.languages, translation ].join(" ") if @session.translated?) }.compact_blank
  end

  def place
    return t(".whole_venue") if @rooms.many? && slot.rooms.size == @rooms.size

    slot.rooms.map(&:name).join(", ")
  end

  def translation
    to = t(".lang.#{@session.translated_language.downcase}")
    @session.translated_type.present? ? t(".#{@session.translated_type}", to:) : "to #{to}"
  end
end
