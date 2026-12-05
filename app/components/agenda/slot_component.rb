# frozen_string_literal: true

module Agenda
  # One slot of the agenda: its time, its rooms below lg, and what it holds. A session
  # links to its first speaker, since a session has no page of its own; a break shows
  # its title.
  class SlotComponent < ViewComponent::Base
    def initialize(slot:, rooms:, **html)
      super()
      @slot = slot
      @session = slot.session
      @rooms = rooms
      @html = html
    end

    def href = @session&.speakers&.first

    def language
      @session.translated? ? "#{@session.language} → #{@session.translated_language}" : @session.language
    end
  end
end
