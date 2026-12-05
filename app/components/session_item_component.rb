# frozen_string_literal: true

# One of a speaker's sessions on their page: its title, when it runs (or TBA before it has a slot),
# the language it is given in with how it is translated, and its description.
class SessionItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :session

  def initialize(session:)
    super()
    @session = session
  end

  private

  def period
    slot = @session.slot
    slot ? "#{slot.day.label} - #{slot.period}" : "TBA"
  end

  def language? = @session.language.present? || @session.translated?

  def translation
    to = t(".lang.#{@session.translated_language.downcase}")
    @session.translated_type.present? ? t(".#{@session.translated_type}", to:) : "to #{to}"
  end
end
