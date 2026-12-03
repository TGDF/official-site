# frozen_string_literal: true

# @display theme front
# One day of the agenda: its date, a header of rooms, and a row per time slot. Below lg the
# table stacks into blocks, each room's sessions under the room's name.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/agendas/show.html.erb
class AgendaComponentPreview < ViewComponent::Preview
  # A day with a slot shared by every room and a slot with a session per room.
  def default
    day = AgendaDay.new(label: "Day 1", date: Date.new(2026, 7, 16))
    day.times.build(label: "09:00 - 09:30", single: true).agendas.build(subject: "開幕", language: "ZH")
    slot = day.times.build(label: "09:30 - 10:30")
    slot.agendas.build(subject: "八點檔 IP 的遊戲化路徑", room_id: 1, language: "ZH")
    slot.agendas.build(subject: "Shipping a Console Port", room_id: 2, language: "EN")
    render(AgendaComponent.new(day:, rooms: rooms(2)))
  end

  # A day across five rooms, as the event runs it: long Chinese subjects and tags wrap inside
  # their room's column, and a room without a session shows TBA.
  def five_rooms
    day = AgendaDay.new(label: "In-Person Day 1", date: Date.new(2026, 7, 15))
    slot = day.times.build(label: "13:30 - 14:30")
    [ "《紀念碑谷 3》：鑑往創新，打造現代續作", "從概念設計到虛幻引擎，在前期階段探索遊戲視覺的可能性",
      "突破 XR 極限：在最新裝置上運用 Unity 打造沉浸式體驗", "在變局中創新：全球遊戲產業如何於時局紛擾中持續前行" ]
      .each.with_index(1) do |subject, room_id|
        agenda = slot.agendas.build(subject:, room_id:, language: "ZH", begin_at: "13:30", end_at: "14:30")
        agenda.tags.build(name: "製程與管理")
        agenda.tags.build(name: "生成式AI")
      end
    render(AgendaComponent.new(day:, rooms: rooms(5)))
  end

  # A day without any time slot yet: only its date and the room header.
  def empty
    render(AgendaComponent.new(day: AgendaDay.new(label: "Day 2", date: Date.new(2026, 7, 17)), rooms: rooms(2)))
  end

  private

  def rooms(count)
    %w[101AD 101B 101C 102 202].first(count).map.with_index(1) { |name, id| Room.new(id:, name:) }
  end
end
