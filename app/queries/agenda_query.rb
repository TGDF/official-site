# frozen_string_literal: true

class AgendaQuery
  def days = Day.includes(slots: [ :rooms, { session: %i[speakers tags] } ])

  def session(id) = Session.includes(:speakers, :tags, slot: %i[day rooms]).find_by(id:)
end
