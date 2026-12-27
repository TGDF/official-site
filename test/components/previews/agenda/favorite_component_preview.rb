# frozen_string_literal: true

module Agenda
  # @logical_path molecules
  # @display theme front
  #
  # One session in the list of a visitor's favourites: its time and rooms, its title, which leads to it in the
  # agenda, and its star.
  #
  # - Level: Molecule
  # - Kind: Domain
  # - Used in: app/components/agenda/panel_component.html.erb
  class FavoriteComponentPreview < ViewComponent::Preview
    # A session over one room; the page's script shows it once it is kept.
    # @param rooms text
    def default(rooms: "101AD")
      slot = Slot.new(starts_at: "09:30", ends_at: "10:30")
      slot.build_session(id: 1, subject: "《紀念碑谷 3》：鑑往創新，打造現代續作", language: "ZH")
      render(FavoriteComponent.new(slot:, rooms:))
    end
  end
end
