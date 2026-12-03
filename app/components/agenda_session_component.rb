# frozen_string_literal: true

# A session in the agenda: its own time, subject, speakers, language and tags. The
# subject links to the first speaker, since a session has no page of its own.
class AgendaSessionComponent < ViewComponent::Base
  with_collection_parameter :agenda

  delegate :agenda_period, :agenda_speaker_links, to: :helpers

  def initialize(agenda:)
    super()
    @agenda = agenda
  end

  def language
    @agenda.translated? ? "#{@agenda.language} → #{@agenda.translated_language}" : @agenda.language
  end
end
