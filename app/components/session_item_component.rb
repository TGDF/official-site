# frozen_string_literal: true

# One of a speaker's sessions on their page: when and where it runs (or TBA before it has a slot) on
# a ribbon, its title, the language it is given in with how it is translated, its tags and its description.
class SessionItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :session

  def initialize(session:)
    super()
    @session = session
  end

  private

  def place
    slot = @session.slot
    slot ? [ slot.day.label, slot.period, slot.rooms.map(&:name).join(", ").presence ].compact : [ "TBA" ]
  end

  def tags = @session.tags.map(&:name).join(t(".separator"))

  def translation
    to = t(".lang.#{@session.translated_language.downcase}")
    @session.translated_type.present? ? t(".#{@session.translated_type}", to:) : "to #{to}"
  end
end
