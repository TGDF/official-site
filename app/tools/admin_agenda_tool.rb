# frozen_string_literal: true

class AdminAgendaTool < AgendaTool
  include AdminTool

  def list(**)
    days, unscheduled = with_tenant do
      [ Day.order(:date, :id).with_schedule.includes(slots: { session: :rich_text_translations }).to_a, Session.where(slot_id: nil).with_details.to_a ]
    end
    render(template: "agendas/show", assigns: { days:, unscheduled: })
  end

  private

  def show(session) = render(partial: "admin_tools/sessions/session", locals: { session: })
end
