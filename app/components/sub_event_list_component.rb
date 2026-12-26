# frozen_string_literal: true

# SubEventList: when and where the year's events take place, with the way to its tickets, on a Callout over
# the home page's slides. Up to three stand in a row and more in two columns; on a phone always two columns.
class SubEventListComponent < ViewComponent::Base
  include LooksHelper

  def initialize(sub_events:, ticket_url: nil)
    super()
    @sub_events = sub_events.to_a
    @ticket_url = ticket_url
  end

  def render? = @sub_events.any?

  private

  def items
    case @sub_events.size
    when 1 then :one
    when 2..3 then :row
    else :rows
    end
  end
end
