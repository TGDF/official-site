# frozen_string_literal: true

module Agenda
  # @logical_path organisms
  # @display theme front
  # The buttons in the corner of the agenda and the panel they open: rooms, languages and tags, a kind with
  # one option left out. From lg up the panel stands beside the page, below it is a sheet.
  #
  # - Level: Organism
  # - Kind: Domain
  # - Used in: app/views/agendas/show.html.erb
  class PanelComponentPreview < ViewComponent::Preview
    # Three rooms and sessions in two languages; press the button to open the panel.
    def default
      day = Day.new(label: "In-Person Day 1", date: Date.new(2026, 7, 15))
      %w[ZH ZH EN].each { |language| day.slots.build(starts_at: "09:00", ends_at: "10:00").build_session(subject: "議程", language:) }
      render(PanelComponent.new(days: [ day ], rooms: %w[101AD 101B 101C].map.with_index(1) { |name, id| Room.new(id:, name:) }))
    end
  end
end
