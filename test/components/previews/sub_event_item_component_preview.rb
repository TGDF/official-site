# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# One event of the year: its name, dates and place.
#
# - Level: Molecule
# - Kind: Domain
# - Used in: app/components/sub_event_list_component.html.erb
class SubEventItemComponentPreview < ViewComponent::Preview
  # An event of several days at a place.
  # @param name text
  # @param location text
  def default(name: "實體論壇", location: "台北國際會議中心 TICC")
    item(name:, location:, starts_on: "2025-07-09", ends_on: "2025-07-10")
  end

  # An event of one day.
  def one_day
    item(name: "會前工作坊", location: "臺北文創大樓 6F", starts_on: "2025-07-08")
  end

  # An event whose date and place are still open.
  def undecided
    item(name: "獨立遊戲空間")
  end

  private

  def item(**) = render_with_template(template: "sub_event_item_component_preview/item", locals: { sub_event: SubEvent.new(**) })
end
