# frozen_string_literal: true

class AdminAgendaTool < AgendaTool
  include AdminTool

  self.description = <<~TEXT.squish
    The schedule of a year, whether announced or not: list gives every day with its slots, the empty
    ones included, then the sessions without a slot, and names the fields that have no English; get
    gives one session in full. Times are Taipei time (Asia/Taipei, UTC+08:00). Take the session ID
    that get needs from list.
  TEXT

  def list(**)
    days, unscheduled = with_tenant do
      [ Day.order(:date, :id).with_schedule.includes(slots: { session: :rich_text_translations }).to_a, Session.where(slot_id: nil).with_details.to_a ]
    end
    render(template: "agendas/show", assigns: { days:, unscheduled: })
  end

  private

  def show(session) = render(partial: "admin_tools/sessions/session", locals: { session: })
end
