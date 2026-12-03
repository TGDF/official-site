# frozen_string_literal: true

# @display theme front
class AgendaSessionComponentPreview < ViewComponent::Preview
  def default
    agenda = Agenda.new(subject: "廟會、老街與點擊開發", begin_at: "16:30", end_at: "17:00", language: "ZH")
    render(AgendaSessionComponent.new(agenda:))
  end
end
