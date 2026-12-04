# frozen_string_literal: true

# @display theme front
# One time slot of a day's agenda: its label, then its sessions in one cell spanning every
# room or in one cell per room. Shown inside the day's agenda, its real root.
#
# - Level: Part of Agenda
# - Kind: Domain
# - Used in: app/components/agenda_component.html.erb
class AgendaTimeComponentPreview < ViewComponent::Preview
  # A slot with a session in each room; each room's sessions start at the top of their own cell.
  def default
    time = AgendaTime.new(label: "16:30 - 17:30")
    time.sessions.build(subject: "八點檔 IP 的遊戲化路徑", room_id: 1, begin_at: "16:30", end_at: "17:00")
    time.sessions.build(subject: "廟會、老街與點擊開發", room_id: 2)
    render_in_agenda(time)
  end

  # A slot shared by every room, shown as one cell spanning them.
  def single
    time = AgendaTime.new(label: "12:00 - 13:30", single: true)
    time.sessions.build(subject: "午餐")
    render_in_agenda(time)
  end

  # A slot where one room has no session yet, which shows TBA where a session would start.
  def to_be_announced
    time = AgendaTime.new(label: "14:00 - 15:00")
    time.sessions.build(subject: "八點檔 IP 的遊戲化路徑", room_id: 1)
    render_in_agenda(time)
  end

  # Two shorter sessions sharing a room in one slot, stacked by time; below lg a rule divides them.
  def stacked
    time = AgendaTime.new(label: "15:00 - 16:00")
    time.sessions.build(subject: "U/DAY 開發者提案 (1)", room_id: 1, begin_at: "15:00", end_at: "15:30")
    time.sessions.build(subject: "U/DAY 開發者提案 (2)", room_id: 1, begin_at: "15:30", end_at: "16:00")
    time.sessions.build(subject: "「有話要說」：電子遊戲世界中的願景與主題", room_id: 2, begin_at: "15:00", end_at: "16:00")
    render_in_agenda(time)
  end

  private

  def render_in_agenda(time)
    day = Day.new(label: "Day 1", date: Date.new(2026, 7, 16))
    day.times << time
    render(AgendaComponent.new(day:, rooms: [ Room.new(id: 1, name: "101AD"), Room.new(id: 2, name: "101B") ]))
  end
end
