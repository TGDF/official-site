# frozen_string_literal: true

# SubEventItem: one event of the year in a description list: its name, then its dates large and its place.
# A date range may break after its dash, never inside a date.
class SubEventItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :sub_event

  def initialize(sub_event:, **html)
    super()
    @sub_event = sub_event
    @html = html
  end

  private

  def period
    return t("sub_events.undecided") if @sub_event.days.empty?

    safe_join(@sub_event.days.map { |date, text| tag.time(text, datetime: date.iso8601, class: "whitespace-nowrap") }, " – ")
  end
end
