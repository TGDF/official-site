# frozen_string_literal: true

class SpeakersQuery
  def all = Speaker.all

  def find(slug) = Speaker.includes(sessions: [ { slot: %i[day rooms] }, :rich_text_translations ]).find_by(slug:)
end
