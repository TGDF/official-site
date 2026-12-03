# frozen_string_literal: true

module Ui
  # A select for one attribute of an admin form, from choices or from records.
  #
  # - Level: Element
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.select`, `f.collection_select`), app/views/admin/agendas/_form.html.erb, app/views/admin/agenda_times/_form.html.erb, app/views/admin/sliders/_form.html.erb and 4 more
  # @display theme admin
  class SelectComponentPreview < ViewComponent::Preview
    # Choices from a list, with a blank first option.
    # @param include_blank toggle
    def default(include_blank: true)
      render(Ui::SelectComponent.new(object_name: :agenda, method: :language, choices: Agenda.languages.keys,
                                     options: { include_blank: }))
    end

    # Choices from a collection of records.
    def collection
      render(Ui::SelectComponent.new(object_name: :agenda, method: :room_id, collection: rooms,
                                     options: { include_blank: true }))
    end

    # A collection that takes several values, as an agenda picks its speakers.
    def multiple
      render(Ui::SelectComponent.new(object_name: :agenda, method: :room_ids, collection: rooms, multiple: true))
    end

    private

    def rooms
      [ "Main Hall", "Room A", "Room B" ].each_with_index.map { |name, index| Room.new(id: index + 1, name:) }
    end
  end
end
