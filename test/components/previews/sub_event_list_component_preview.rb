# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# When and where the year's events take place, over the foot of the home page's slides.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb
class SubEventListComponentPreview < ViewComponent::Preview
  EVENTS = [
    { name: "實體論壇", location: "台北國際會議中心 TICC", starts_on: "2025-07-09", ends_on: "2025-07-10" },
    { name: "線上直播", location: "Twitch 免費線上議程", starts_on: "2025-07-12", ends_on: "2025-07-13" },
    { name: "會前工作坊", location: "臺北文創大樓 6F", starts_on: "2025-07-08" },
    { name: "獨立遊戲空間", location: "花博爭艷館", starts_on: "2025-07-31", ends_on: "2025-08-02" }
  ].freeze

  # Up to three events stand in a row from md, and more in two columns.
  # @param count select [1, 2, 3, 4]
  def default(count: 2)
    list(count.to_i, ticket_url: "#")
  end

  # Four events, on two rows.
  def rows
    list(4, ticket_url: "#")
  end

  # A year with one event and no ticket on sale.
  def without_tickets
    list(1)
  end

  # A year without events yet.
  def empty
    list(0)
  end

  private

  def list(count, **)
    render_with_template(template: "sub_event_list_component_preview/list",
                         locals: { sub_events: EVENTS.first(count).map { SubEvent.new(**it) }, ticket_url: nil, ** })
  end
end
