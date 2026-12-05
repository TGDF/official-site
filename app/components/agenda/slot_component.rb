# frozen_string_literal: true

module Agenda
  # One slot of the agenda, the same on the front's day and in the admin's editor: its time, its
  # rooms when the day does not show them as columns, and what it holds. A session is the slot's
  # heading and links to its first speaker, since a session has no page of its own; a break shows
  # its title. A slot holding neither is `data-empty` and shows only its time.
  #
  # A slot shorter than `compact_below` minutes is `data-compact` and shows only its time and
  # heading, so a grid scaled to time keeps it readable. The front's rows grow with their content,
  # so by default no slot is compact.
  class SlotComponent < ViewComponent::Base
    def initialize(slot:, rooms: nil, compact_below: nil, **html)
      super()
      @slot = slot
      @session = slot.session
      @rooms = rooms
      @compact_below = compact_below
      @html = html
    end

    def empty? = @session.nil? && @slot.title.blank?

    def compact? = @compact_below.present? && minutes < @compact_below

    def detailed? = !empty? && !compact?

    def speakers = @session&.speakers.to_a

    def tags = @session&.tags.to_a

    def href = speakers.first

    def language
      @session.translated? ? "#{@session.language} → #{@session.translated_language}" : @session.language
    end

    # An empty slot is a place on an edged card; a filled one sits on its muted surface.
    def card
      Ui::CardComponent.new(variant: empty? ? :outline : :muted, shape: :surface, tag: :article, **@html,
                            data: { **@html.fetch(:data, {}), **states },
                            class: class_names("flex flex-col gap-1 p-4 text-center", @html[:class]))
    end

    private

    def states = { empty: ("" if empty?), compact: ("" if compact?) }.compact

    def minutes = (@slot.ends_at - @slot.starts_at) / 60
  end
end
