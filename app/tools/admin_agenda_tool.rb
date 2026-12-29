# frozen_string_literal: true

class AdminAgendaTool < AgendaTool
  include AdminTool

  def list(**)
    days, unscheduled = with_tenant { [ Day.order(:date, :id).with_schedule.to_a, Session.where(slot_id: nil).with_details.to_a ] }
    render(template: "agendas/show", assigns: { days:, unscheduled: })
  end

  private

  def show(session) = render(partial: "admin_tools/sessions/session", locals: { session: })
end
