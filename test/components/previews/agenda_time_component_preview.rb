# frozen_string_literal: true

# @display theme front
# One time slot of a day's agenda: its label, then its sessions in one cell spanning every room or in one cell per room.
#
# - Level: Part of Agenda
# - Kind: Domain
# - Used in: app/components/agenda_component.html.erb
class AgendaTimeComponentPreview < ViewComponent::Preview
  # A slot with a session in each room.
  def default
    time = AgendaTime.new(label: "16:30 - 17:30")
    time.agendas.build(subject: "八點檔 IP 的遊戲化路徑", room_id: 1, begin_at: "16:30", end_at: "17:00")
    time.agendas.build(subject: "廟會、老街與點擊開發", room_id: 2)
    render_in_agenda(time)
  end

  # A slot shared by every room, shown as one cell spanning them.
  def single
    time = AgendaTime.new(label: "12:00 - 13:30", single: true)
    time.agendas.build(subject: "午餐")
    render_in_agenda(time)
  end

  # A slot where one room has no session yet, which shows TBA.
  def to_be_announced
    time = AgendaTime.new(label: "14:00 - 15:00")
    time.agendas.build(subject: "八點檔 IP 的遊戲化路徑", room_id: 1)
    render_in_agenda(time)
  end

  private

  def render_in_agenda(time)
    render_with_template(template: "agenda_time_component_preview/agenda",
                         locals: { time:, rooms: [ Room.new(id: 1, name: "R0"), Room.new(id: 2, name: "R1") ] })
  end
end
