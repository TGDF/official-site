# frozen_string_literal: true

module Ui
  # @logical_path atoms
  #
  # An option that stays pressed until it is pressed again, on ui-sdk Toggle. The agenda offers its
  # rooms, languages and tags with them, each with how many sessions it holds.
  #
  # - Level: Atom
  # - Kind: Forms
  # - Used in: app/components/ui/toggle_group_component.rb
  class ToggleComponentPreview < ViewComponent::Preview
    # An option of the agenda; without a count it shows its name alone, as a room does.
    # @param label text
    # @param count number
    def default(label: "程式", count: 10)
      render(ToggleComponent.new(value: "programming", count:)) { label }
    end
  end
end
