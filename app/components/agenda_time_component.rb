# frozen_string_literal: true

# One row of a day's agenda: the slot label, then its sessions in one cell spanning
# every room or in one cell per room.
class AgendaTimeComponent < ViewComponent::Base
  with_collection_parameter :time

  def initialize(time:, rooms:)
    super()
    @time = time
    @rooms = rooms
  end

  def sessions(agendas)
    render(AgendaSessionComponent.with_collection(agendas)).presence || "TBA"
  end
end
