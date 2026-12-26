# frozen_string_literal: true

module Agenda
  # One slot of the agenda, on the front's day and in the admin's editor: its time, its rooms and what it
  # holds. A session is the slot's heading and links to its first speaker, since a session has no page of
  # its own; a break shows its title. A slot holding neither is `data-empty` and shows only its time.
  #
  # The front draws a session as a card, its rooms, or the whole venue, on a ribbon that turns bright and
  # says so while it runs, and a break as a ruled line. One speaker comes with their title, several with
  # their names only; only an interpreted session names its languages. A `featured` session, one the
  # whole venue attends, adds its first speaker's picture and takes the reading size. The heading's link
  # covers the card; every speaker's name stays above it, underlined under the pointer and opening their
  # own page.
  #
  # What is still to be announced is kept back by `tba:`: a session's `:speakers`, whom it then neither names,
  # shows nor links to, or the whole `:session`, of which only its time and rooms stay.
  #
  # A slot shorter than `compact_below` minutes is `data-compact` and shows only its time and
  # heading, closer to its edge, so a grid scaled to time keeps it readable. The front's rows grow
  # with their content, so by default no slot is compact.
  #
  # A slot names when it starts and ends. On the front's day the period it fills is named beside it, so an
  # `untimed` slot leaves that out; a break then names its end below lg, where nothing else does.
  #
  # The editor gives the slot its own part: `tag:` names the element, `link:` the options of the one
  # link its time and heading become, so a press on it opens the slot's form and its speakers stay
  # plain text, and its content, such as the editor's handles, follows the slot's own parts.
  class SlotComponent < ViewComponent::Base
    include LooksHelper

    TBA = [ nil, :speakers, :session ].freeze

    def initialize(slot:, rooms: nil, untimed: false, featured: false, tba: nil, compact_below: nil, tag: :article, link: nil, **html)
      super()
      raise ArgumentError, "Unknown part to be announced #{tba.inspect}" unless TBA.include?(tba)

      @slot = slot
      @session = slot.session
      @rooms = rooms
      @period = slot.period
      @untimed = untimed
      @featured = featured
      @tba = tba
      @compact_below = compact_below
      @tag = tag
      @link = link
      @html = html
    end

    # A session on the front is a card; the editor and a short slot keep the plain form.
    def card? = plain? && @session.present?

    # A slot holding a title only.
    def break? = plain? && @session.nil?

    def picture? = @featured && speakers.any?

    def empty? = @session.nil? && @slot.title.blank?

    def untimed? = @untimed

    def ending = t(".until", time: @slot.ends_at.strftime("%H:%M"))

    def density = ("comfortable" if @featured)

    def compact? = @compact_below.present? && minutes < @compact_below

    def detailed? = !empty? && !compact?

    # Whether a part is kept back; without its session, a slot has none of the parts it holds.
    def tba?(part) = @tba == :session || @tba == part

    def name = tba?(:session) ? t(".session_tba") : @slot.heading

    def speakers = tba?(:speakers) ? [] : @session&.speakers.to_a

    def tags = tba?(:session) ? [] : @session&.tags.to_a

    def languages = (@session.languages if @session.foreign_to?(I18n.locale) && !tba?(:session))

    # The plain form's heading, linked to the first speaker unless it is inside the slot's own link.
    def heading
      return name if @link || speakers.empty?

      render(Ui::LinkComponent.new(href: speakers.first, underline: :none, tone: :inherit)) { name }
    end

    # A break's element on the front, which its page's scripts mark while it runs.
    def attributes = { **@html, class: look(:agenda_slot, :break, class: @html[:class]) }

    # An empty slot is a place on an edged surface; a filled one sits on its muted surface.
    def surface
      Ui::SurfaceComponent.new(variant: empty? ? :outline : :muted, padding: compact? ? :xs : :md, tag: @tag, **@html,
                            data: { **@html.fetch(:data, {}), **states }, class: look(:agenda_slot, class: @html[:class]))
    end

    def link = Ui::LinkComponent.new(**@link, underline: :none, class: line)

    # A compact slot keeps its time and heading on one line, so a short slot still names its session.
    def line = look(:agenda_slot, compact? ? :line : :lines)

    private

    def plain? = @link.nil? && detailed?

    def states = { empty: ("" if empty?), compact: ("" if compact?) }.compact

    def minutes = (@slot.ends_at - @slot.starts_at) / 60
  end
end
