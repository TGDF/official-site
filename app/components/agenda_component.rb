# frozen_string_literal: true

class AgendaComponent < ViewComponent::Base
  with_collection_parameter :day

  def initialize(day:, rooms:, **html)
    super()
    @day = day
    @rooms = rooms
    @html = html
  end
end
