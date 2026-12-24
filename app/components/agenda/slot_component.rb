# frozen_string_literal: true

module Agenda
  # One slot of the agenda, the same on the front's day and in the admin's editor: its time, its
  # rooms when the day does not show them as columns, and what it holds. A session is the slot's
  # heading and links to its first speaker, since a session has no page of its own; a break shows
  # its title. A slot holding neither is `data-empty` and shows only its time.
  #
  # A slot shorter than `compact_below` minutes is `data-compact` and shows only its time and
  # heading, closer to its edge, so a grid scaled to time keeps it readable. The front's rows grow
  # with their content, so by default no slot is compact.
  #
  # On the front's day a start-time heading names the slot's start below lg, so a `headed` slot
  # shows only when it ends there, and its whole period from lg up.
  #
  # The editor gives the slot its own part: `tag:` names the element, `link:` the options of the one
  # link its time and heading become, so a press on it opens the slot's form and its speakers stay
  # plain text, `interactions:` what the surface lets the person do with it, and its content, such as
  # the editor's handles, follows the slot's own parts.
  class SlotComponent < ViewComponent::Base
    include LooksHelper

    def initialize(slot:, rooms: nil, headed: false, compact_below: nil, tag: :article, link: nil, interactions: [], **html)
      super()
      @slot = slot
      @session = slot.session
      @rooms = rooms
      @period = slot.period
      @headed = headed
      @compact_below = compact_below
      @tag = tag
      @link = link
      @interactions = interactions
      @html = html
    end

    def empty? = @session.nil? && @slot.title.blank?

    def headed? = @headed

    def ending = t(".until", time: @slot.ends_at.strftime("%H:%M"))

    def compact? = @compact_below.present? && minutes < @compact_below

    def detailed? = !empty? && !compact?

    def speakers = @session&.speakers.to_a

    def tags = @session&.tags.to_a

    # The heading's own link, to the first speaker; inside the slot's link it links nowhere else.
    def href = (speakers.first unless @link)

    def language
      @session.translated? ? "#{@session.language} → #{@session.translated_language}" : @session.language
    end

    # An empty slot is a place on an edged surface; a filled one sits on its muted surface, square when
    # it shows its details and rounded when compact.
    def surface
      Ui::SurfaceComponent.new(variant: empty? ? :outline : :muted, shape: detailed? ? :square : :surface,
                            padding: compact? ? :compact : :part, interactions: @interactions, tag: @tag, **@html,
                            data: { **@html.fetch(:data, {}), **states }, class: look(:agenda_slot, class: @html[:class]))
    end

    def link = Ui::LinkComponent.new(**@link, variant: :emphasis, class: line)

    # A compact slot keeps its time and heading on one line, so a short slot still names its session.
    def line = look(:agenda_slot, compact? ? :line : :lines)

    private

    def states = { empty: ("" if empty?), compact: ("" if compact?) }.compact

    def minutes = (@slot.ends_at - @slot.starts_at) / 60
  end
end
