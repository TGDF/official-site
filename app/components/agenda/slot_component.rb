# frozen_string_literal: true

module Agenda
  # One slot of the agenda: its time, its rooms below lg, and what it holds. A session
  # links to its first speaker, since a session has no page of its own; a break shows
  # its title. Editable links the slot to its form, and names an empty slot by its day
  # and time.
  class SlotComponent < ViewComponent::Base
    def initialize(slot:, rooms:, editable: false, **html)
      super()
      @slot = slot
      @session = slot.session
      @rooms = rooms
      @editable = editable
      @html = html
    end

    def href
      return edit_admin_slot_path(@slot) if @editable

      @session&.speakers&.first
    end

    def language
      @session.translated? ? "#{@session.language} → #{@session.translated_language}" : @session.language
    end
  end
end
