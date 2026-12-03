# frozen_string_literal: true

# @display theme front
class AgendaTimeComponentPreview < ViewComponent::Preview
  def default
    time = AgendaTime.new(label: "16:30 - 17:30")
    time.agendas.build(subject: "八點檔 IP 的遊戲化路徑", room_id: 1, begin_at: "16:30", end_at: "17:00")
    render_with_template(locals: { time:, rooms: [ Room.new(id: 1, name: "R0"), Room.new(id: 2, name: "R1") ] })
  end
end
