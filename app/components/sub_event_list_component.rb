# frozen_string_literal: true

# SubEventList: when and where the year's events take place, with the way to its tickets, on a Callout over
# the home page's slides, or its Hero until it has any (`overlap:`). Up to three stand in a row and more in two columns; on a phone always two columns.
# A year without events says its dates are undecided, so the panel never leaves the page's head bare.
class SubEventListComponent < ViewComponent::Base
  include LooksHelper

  def initialize(sub_events:, ticket_url: nil, overlap: :sm)
    super()
    @sub_events = sub_events.presence.to_a
    @ticket_url = ticket_url
    @overlap = overlap
  end

  # Named once it renders, when the locale's texts are known.
  def before_render
    @sub_events = [ SubEvent.new(name: t("sub_events.dates")) ] if @sub_events.empty?
  end

  private

  def items
    case @sub_events.size
    when 1 then :one
    when 2..3 then :row
    else :rows
    end
  end
end
