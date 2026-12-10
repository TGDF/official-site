# frozen_string_literal: true

# Each year's event is one Site, newest first; agents name a year by its domain.
class EventsQuery
  def all = Site.all

  def find(domain) = Site.find_by(domain:)
end
