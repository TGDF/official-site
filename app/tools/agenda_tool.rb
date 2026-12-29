# frozen_string_literal: true

class AgendaTool < ApplicationTool
  self.title = "Agenda"
  self.section = :agenda
  self.description = <<~TEXT.squish
    The schedule of a year: list gives every day with its time slots, rooms, sessions and speakers;
    get gives one session in full, with its description, language and interpretation.
    Times are Taipei time (Asia/Taipei, UTC+08:00). Take the session ID that get needs from list.
  TEXT
  self.actions = %w[list get]
  argument :id, "integer", "The session ID from list; get needs it."

  def list(**) = render(template: "agendas/show", assigns: { days: with_tenant { @site.announced?(:agenda) ? Day.with_schedule.to_a : [] } })

  def get(id: nil)
    return error("get needs id. Call agenda with action list for the session IDs.") unless id

    session = with_tenant { Session.with_details.find_by(id:) }
    return error("No session #{id} in #{@site.domain}. Call agenda with action list for the session IDs.") unless session

    show(session)
  end

  private

  def show(session) = render(SessionItemComponent.new(session:))
end
