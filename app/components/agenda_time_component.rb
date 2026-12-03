# frozen_string_literal: true

# One row of a day's agenda: the slot label, then its sessions in one cell spanning
# every room or in one cell per room. A cell without sessions says TBA where a session would start.
class AgendaTimeComponent < ViewComponent::Base
  with_collection_parameter :time

  def initialize(time:, rooms:)
    super()
    @time = time
    @rooms = rooms
  end

  def sessions(agendas)
    render(AgendaSessionComponent.with_collection(agendas)).presence || tag.p("TBA", class: "pt-4")
  end
end
